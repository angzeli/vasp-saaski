/* v0.7 float-float GPU FFT, bench prototype (#15). See metal_fft.h. One thread
   per process; plans are cached for the life of the process. */
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "metal_fft.h"
#include "fft_df64_metal.h" /* generated: zgemm_df64.metal + fft_df64.metal */

/* Inputs are scaled by an exact power of two so that max |x| < 1 (as the ZGEMM
   path pre-scales its operands); outputs are then below n <= 2^27 in float. */
#define ENVELOPE 0x1p1000 /* max |x| below this keeps the scaled-back result finite */
#define MAX_LEN 512       /* two threadgroup buffers of 1024 float4 = 32 KiB */

/* Must match struct FftParams in fft_df64.metal. */
struct fft_params {
    uint32_t len, stride, lines, group, nradix, across;
    int32_t sign;
    uint32_t pad, radix[16];
};
_Static_assert(sizeof(struct fft_params) == 96, "layout must match the Metal struct");

struct axis {
    struct fft_params p;
    void *tw; /* id<MTLBuffer>, retained */
    NSUInteger threads, groups;
};

struct plan {
    int d[3], sign;
    size_t n;
    struct axis ax[3];
    struct plan *next;
};

static id<MTLDevice> device;
static id<MTLCommandQueue> queue;
static id<MTLComputePipelineState> axis_pso, split_pso;
static id<MTLBuffer> staging, work;
static id<MTLSharedEvent> event; /* spin wait: polled, as VMB_GPU_WAIT=spin */
static uint64_t event_value;
static struct plan *plans;
static char device_name[256];

static double now(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) * 1e-9; }

int mfft_init(char *err, size_t err_size)
{
    if (device)
        return 0;
    @autoreleasepool {
        device = MTLCreateSystemDefaultDevice();
        if (!device) {
            snprintf(err, err_size, "no Metal device");
            return -1;
        }
        snprintf(device_name, sizeof device_name, "%s", device.name.UTF8String);
        MTLCompileOptions *options = [MTLCompileOptions new];
        options.mathMode = MTLMathModeSafe; /* IEEE semantics for the df operations */
        options.mathFloatingPointFunctions = MTLMathFloatingPointFunctionsPrecise;
        NSString *source = [[NSString alloc] initWithBytes:vmb_fft_source
                                                    length:vmb_fft_source_len
                                                  encoding:NSUTF8StringEncoding];
        NSError *error = nil;
        id<MTLLibrary> library = [device newLibraryWithSource:source options:options error:&error];
        id<MTLFunction> fa = [library newFunctionWithName:@"fft_df64_axis"];
        id<MTLFunction> fs = [library newFunctionWithName:@"fft_split_f64"];
        if (fa)
            axis_pso = [device newComputePipelineStateWithFunction:fa error:&error];
        if (fs)
            split_pso = [device newComputePipelineStateWithFunction:fs error:&error];
        queue = [device newCommandQueue];
        event = [device newSharedEvent];
        if (!library || !axis_pso || !split_pso || !queue || !event) {
            snprintf(err, err_size, "kernel setup failed: %s",
                     error ? error.localizedDescription.UTF8String : "unknown");
            device = nil;
            return -1;
        }
    }
    return 0;
}

const char *mfft_device_name(void) { return device ? device_name : NULL; }

static void split(double x, float *d)
{
    float hi = (float)x;
    d[0] = hi;
    d[1] = (float)(x - (double)hi);
}

/* exp(sign 2 pi i m / L), m < L, as float-float, from FP64 sincospi. */
static void *twiddles(int len, int sign)
{
    id<MTLBuffer> b = [device newBufferWithLength:16 * (size_t)len
                                          options:MTLResourceStorageModeShared];
    float *t = b.contents;
    for (int m = 0; m < len; m++) {
        double s, c;
        __sincospi(2.0 * m / len, &s, &c);
        split(c, t + 4 * m);
        split(sign * s, t + 4 * m + 2);
    }
    return (void *)CFBridgingRetain(b);
}

static int axis_setup(struct axis *a, int len, uint32_t stride, size_t n, int sign)
{
    if (len < 1 || len > MAX_LEN)
        return -1;
    struct fft_params *p = &a->p;
    memset(p, 0, sizeof *p);
    int rest = len;
    static const int order[4] = {4, 2, 3, 5};
    for (int i = 0; i < 4; i++)
        while (rest % order[i] == 0 && p->nradix < 16) {
            p->radix[p->nradix++] = order[i];
            rest /= order[i];
        }
    if (rest != 1)
        return -1;
    p->len = len;
    p->stride = stride;
    p->lines = (uint32_t)(n / len);
    p->sign = sign;
    p->across = stride != 1;
    /* Contiguous axis: about 256 points per threadgroup. Strided axes: up to 32
       neighbouring lines, so consecutive threads read consecutive addresses. */
    uint32_t cap = 2 * MAX_LEN / len;
    uint32_t g = p->across ? 32 : (len >= 256 ? 1 : 256 / len);
    p->group = g < cap ? g : cap;
    NSUInteger points = (NSUInteger)p->group * len;
    a->threads = points < 256 ? (points + 31) / 32 * 32 : 256;
    if (a->threads > axis_pso.maxTotalThreadsPerThreadgroup)
        a->threads = axis_pso.maxTotalThreadsPerThreadgroup;
    a->groups = (p->lines + p->group - 1) / p->group;
    a->tw = twiddles(len, sign);
    return 0;
}

void *mfft_plan(int d0, int d1, int d2, int sign)
{
    for (struct plan *q = plans; q; q = q->next)
        if (q->d[0] == d0 && q->d[1] == d1 && q->d[2] == d2 && q->sign == sign)
            return q;
    if (!device || (sign != -1 && sign != 1))
        return NULL;
    struct plan *q = calloc(1, sizeof *q);
    q->d[0] = d0, q->d[1] = d1, q->d[2] = d2, q->sign = sign;
    q->n = (size_t)d0 * d1 * d2;
    @autoreleasepool {
        if (axis_setup(&q->ax[0], d2, 1, q->n, sign) ||
            axis_setup(&q->ax[1], d1, (uint32_t)d2, q->n, sign) ||
            axis_setup(&q->ax[2], d0, (uint32_t)d1 * d2, q->n, sign)) {
            free(q); /* a leaked twiddle buffer at most; plans are few */
            return NULL;
        }
    }
    q->next = plans;
    plans = q;
    return q;
}

static id<MTLBuffer> grow(id<MTLBuffer> b, size_t bytes)
{
    if (!b || b.length < bytes)
        b = [device newBufferWithLength:bytes options:MTLResourceStorageModeShared];
    return b;
}

int mfft_execute(void *handle, double *x, int convert, int wait, struct mfft_timing *t)
{
    struct plan *q = handle;
    const size_t n = q->n, nd = 2 * n;
    double t0 = now(), maxabs = 0.0;
    for (size_t e = 0; e < nd; e++) {
        double a = fabs(x[e]);
        if (!(a < ENVELOPE))
            return 1;
        maxabs = a > maxabs ? a : maxabs;
    }
    if (maxabs > 0.0 && maxabs < 0x1p-900) /* keep results out of the FP64 subnormals */
        return 1;
    /* 2^shift > max |x|: scaled inputs lie in (-1, 1). */
    const int shift = maxabs > 0.0 ? ilogb(maxabs) + 1 : 0;
    @autoreleasepool {
        staging = convert == MFFT_CONVERT_GPU ? grow(staging, 16 * n) : staging;
        work = grow(work, 16 * n);
        if (!work || (convert == MFFT_CONVERT_GPU && !staging))
            return -1;
        if (convert == MFFT_CONVERT_GPU) {
            memcpy(staging.contents, x, 16 * n);
        } else {
            float *d = work.contents;
            for (size_t e = 0; e < nd; e++)
                split(ldexp(x[e], -shift), d + 2 * e);
        }
        double t1 = now();

        id<MTLCommandBuffer> cb = wait == MFFT_WAIT_SPIN ? [queue commandBufferWithUnretainedReferences]
                                                         : [queue commandBuffer];
        id<MTLComputeCommandEncoder> enc = [cb computeCommandEncoder];
        if (!cb || !enc)
            return -1;
        if (convert == MFFT_CONVERT_GPU) {
            int32_t cs[2] = {(int32_t)n, shift};
            [enc setComputePipelineState:split_pso];
            [enc setBuffer:staging offset:0 atIndex:0];
            [enc setBuffer:work offset:0 atIndex:1];
            [enc setBytes:cs length:sizeof cs atIndex:2];
            [enc dispatchThreads:MTLSizeMake(n, 1, 1) threadsPerThreadgroup:MTLSizeMake(256, 1, 1)];
            [enc memoryBarrierWithScope:MTLBarrierScopeBuffers];
        }
        [enc setComputePipelineState:axis_pso];
        [enc setBuffer:work offset:0 atIndex:0];
        for (int i = 0; i < 3; i++) {
            const struct axis *a = &q->ax[i];
            NSUInteger bytes = 16 * (NSUInteger)a->p.group * a->p.len;
            [enc setBuffer:(__bridge id<MTLBuffer>)a->tw offset:0 atIndex:1];
            [enc setBytes:&a->p length:sizeof a->p atIndex:2];
            [enc setThreadgroupMemoryLength:bytes atIndex:0];
            [enc setThreadgroupMemoryLength:bytes atIndex:1];
            [enc dispatchThreadgroups:MTLSizeMake(a->groups, 1, 1)
                threadsPerThreadgroup:MTLSizeMake(a->threads, 1, 1)];
            if (i < 2)
                [enc memoryBarrierWithScope:MTLBarrierScopeBuffers];
        }
        [enc endEncoding];
        const uint64_t target = ++event_value;
        if (wait == MFFT_WAIT_SPIN)
            [cb encodeSignalEvent:event value:target];
        [cb commit];
        double t2 = now();
        if (wait == MFFT_WAIT_SPIN) {
            while (event.signaledValue < target && cb.status < MTLCommandBufferStatusCompleted)
                __builtin_arm_yield();
        } else {
            [cb waitUntilCompleted];
        }
        double t3 = now();
        if (wait == MFFT_WAIT_SPIN ? event.signaledValue < target ||
                                         cb.status == MTLCommandBufferStatusError || cb.error
                                   : cb.status != MTLCommandBufferStatusCompleted || cb.error)
            return -1;

        const float *o = work.contents;
        const double f = ldexp(1.0, shift); /* exact: shift is within [-1074, 1000] */
        for (size_t e = 0; e < nd; e++)
            x[e] = ((double)o[2 * e] + (double)o[2 * e + 1]) * f;
        double t4 = now();
        if (t) {
            *t = (struct mfft_timing){.prep = t1 - t0, .encode = t2 - t1, .wait = t3 - t2,
                                      .join = t4 - t3};
            if (cb.GPUEndTime > cb.GPUStartTime) {
                t->gpu = cb.GPUEndTime - cb.GPUStartTime;
                t->queue = cb.GPUStartTime - t2; /* GPU timestamps share the host time base */
                t->wake = t3 - cb.GPUEndTime;
            }
        }
    }
    return 0;
}

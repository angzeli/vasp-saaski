/* v0.7 per-call round trip of a Metal compute dispatch, by wait method (#14).
 *
 *   gpu_latency --output NEW.tsv [--calls N] [--reps R] [--threads T] [--start-at UNIX]
 *
 * Each call does what the backend does per ZGEMM or FFT: one command buffer,
 * one compute encoder, one dispatch of T threads (a near-empty kernel), commit,
 * wait. Methods, measured in rotating order within each repetition:
 *   block            retained command buffer, waitUntilCompleted (v0.1-v0.6,
 *                    VMB_GPU_WAIT=block)
 *   block-unretained unretained references, waitUntilCompleted
 *   status-retained  retained, poll of the command buffer status
 *   status           unretained, poll of the status
 *   event            unretained, signal a shared event, poll its value
 *                    (VMB_GPU_WAIT=spin)
 * Per call: total (encode start to the thread running again), and from Metal's
 * GPU timestamps queue (commit to GPU start), gpu (execution) and wake (GPU end
 * to the thread running again). One row per method: medians and the 90th and
 * 99th percentiles of total, medians of the parts, in microseconds.
 * scripts/run_replicas.py starts N copies with a common --start-at. */
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <time.h>
#include <unistd.h>

enum { BLOCK, BLOCK_UNRETAINED, STATUS_RETAINED, STATUS, EVENT, NMETHOD };
static const char *const names[NMETHOD] = {"block", "block-unretained", "status-retained",
                                           "status", "event"};

static const char *source =
    "#include <metal_stdlib>\n"
    "using namespace metal;\n"
    "kernel void touch(device uint *out [[buffer(0)]], uint gid [[thread_position_in_grid]])\n"
    "{ if (gid == 0) out[0] += 1u; }\n";

static double now(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) * 1e-9; }

__attribute__((noreturn)) static void die(const char *msg)
{
    fprintf(stderr, "gpu_latency: %s\n", msg);
    exit(2);
}

static int cmp_double(const void *a, const void *b)
{
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

static double pct(double *v, size_t n, double q)
{
    qsort(v, n, sizeof *v, cmp_double);
    return v[(size_t)(q * (double)(n - 1) + 0.5)];
}

int main(int argc, char **argv)
{
    const char *output = NULL;
    int calls = 200, reps = 11, threads = 32;
    double start_at = 0.0;
    for (int i = 1; i < argc; i += 2) {
        const char *v = i + 1 < argc ? argv[i + 1] : NULL;
        if (!v)
            die("option without a value");
        if (!strcmp(argv[i], "--output")) output = v;
        else if (!strcmp(argv[i], "--calls")) calls = atoi(v);
        else if (!strcmp(argv[i], "--reps")) reps = atoi(v);
        else if (!strcmp(argv[i], "--threads")) threads = atoi(v);
        else if (!strcmp(argv[i], "--start-at")) start_at = atof(v);
        else die("unknown option");
    }
    if (!output || calls < 1 || reps < 3 || threads < 1)
        die("usage: gpu_latency --output NEW.tsv [--calls N>=1] [--reps R>=3] [--threads T>=1] "
            "[--start-at UNIX]");
    FILE *out = fopen(output, "wx");
    if (!out)
        die("cannot create --output (it must not exist)");

    id<MTLDevice> device = MTLCreateSystemDefaultDevice();
    if (!device)
        die("no Metal device");
    NSError *error = nil;
    id<MTLLibrary> lib = [device newLibraryWithSource:@(source) options:nil error:&error];
    id<MTLComputePipelineState> pso =
        [device newComputePipelineStateWithFunction:[lib newFunctionWithName:@"touch"] error:&error];
    id<MTLCommandQueue> queue = [device newCommandQueue];
    id<MTLBuffer> buf = [device newBufferWithLength:64 options:MTLResourceStorageModeShared];
    id<MTLSharedEvent> event = [device newSharedEvent];
    if (!pso || !queue || !buf || !event)
        die("Metal setup failed");
    uint64_t event_value = 0;

    fprintf(out, "# device=%s calls=%d reps=%d threads=%d pid=%d\n", device.name.UTF8String,
            calls, reps, threads, (int)getpid());
    if (start_at > 0.0) {
        struct timeval tv;
        gettimeofday(&tv, NULL);
        double wait = start_at - (tv.tv_sec + tv.tv_usec * 1e-6);
        if (wait > 120.0)
            die("--start-at is more than 120 s away");
        if (wait > 0.0)
            usleep((useconds_t)(wait * 1e6));
        fprintf(out, "# start_at=%.3f waited_s=%.3f\n", start_at, wait > 0.0 ? wait : 0.0);
    }

    size_t per = (size_t)calls * reps;
    double *tot[NMETHOD], *que[NMETHOD], *gpu[NMETHOD], *wak[NMETHOD];
    for (int m = 0; m < NMETHOD; m++) {
        tot[m] = malloc(per * sizeof(double));
        que[m] = malloc(per * sizeof(double));
        gpu[m] = malloc(per * sizeof(double));
        wak[m] = malloc(per * sizeof(double));
    }
    /* Untimed warm-up of every method. */
    for (int r = -1; r < reps; r++)
        for (int o = 0; o < NMETHOD; o++) {
            int m = (o + (r < 0 ? 0 : r)) % NMETHOD; /* rotate the order per repetition */
            int unretained = m == BLOCK_UNRETAINED || m == STATUS || m == EVENT;
            for (int c = 0; c < (r < 0 ? 10 : calls); c++) {
                @autoreleasepool {
                    double t0 = now();
                    id<MTLCommandBuffer> cb = unretained ? [queue commandBufferWithUnretainedReferences]
                                                         : [queue commandBuffer];
                    id<MTLComputeCommandEncoder> enc = [cb computeCommandEncoder];
                    [enc setComputePipelineState:pso];
                    [enc setBuffer:buf offset:0 atIndex:0];
                    [enc dispatchThreads:MTLSizeMake(threads, 1, 1)
                        threadsPerThreadgroup:MTLSizeMake(threads < 256 ? threads : 256, 1, 1)];
                    [enc endEncoding];
                    if (m == EVENT)
                        [cb encodeSignalEvent:event value:++event_value];
                    [cb commit];
                    double t1 = now();
                    if (m == BLOCK || m == BLOCK_UNRETAINED) {
                        [cb waitUntilCompleted];
                    } else if (m == EVENT) {
                        while (event.signaledValue < event_value)
                            __builtin_arm_yield();
                    } else {
                        while (cb.status < MTLCommandBufferStatusCompleted)
                            __builtin_arm_yield();
                    }
                    double t2 = now();
                    if (m == EVENT)
                        [cb waitUntilCompleted]; /* timestamps are final only after completion */
                    if (cb.status != MTLCommandBufferStatusCompleted)
                        die("command buffer failed");
                    if (r < 0)
                        continue;
                    size_t i = (size_t)r * calls + c;
                    tot[m][i] = (t2 - t0) * 1e6;
                    que[m][i] = (cb.GPUStartTime - t1) * 1e6;
                    gpu[m][i] = (cb.GPUEndTime - cb.GPUStartTime) * 1e6;
                    wak[m][i] = (t2 - cb.GPUEndTime) * 1e6;
                }
            }
        }
    fprintf(out, "method\tcalls\ttotal_p50_us\ttotal_p90_us\ttotal_p99_us\tqueue_p50_us"
                 "\tgpu_p50_us\twake_p50_us\n");
    for (int m = 0; m < NMETHOD; m++)
        fprintf(out, "%s\t%zu\t%.2f\t%.2f\t%.2f\t%.2f\t%.2f\t%.2f\n", names[m], per,
                pct(tot[m], per, 0.5), pct(tot[m], per, 0.9), pct(tot[m], per, 0.99),
                pct(que[m], per, 0.5), pct(gpu[m], per, 0.5), pct(wak[m], per, 0.5));
    fclose(out);
    return 0;
}

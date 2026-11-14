/* v0.7 float-float GPU FFT, bench prototype (#15): complex 3D transforms in
 * place, unnormalised, with FFTW's sign convention, on 2-, 3- and 5-smooth
 * dimensions of at most 512 points each. Used by fftw_replay --lib metal and
 * tests/test_metal_fft.c; it is not part of libvmb.a. */
#ifndef METAL_FFT_H
#define METAL_FFT_H

#include <stddef.h>

/* Seconds per execute. prep: envelope scan plus the copy (gpu conversion) or
   the CPU split (cpu conversion); encode: command encoding to commit; wait:
   commit to the waiting thread running again; gpu, queue, wake: Metal's GPU
   timestamps (execution; commit to GPU start; GPU end to wake-up); join:
   float-float back to FP64 on the CPU. */
struct mfft_timing {
    double prep, encode, wait, gpu, queue, wake, join;
};

enum { MFFT_CONVERT_CPU = 0, MFFT_CONVERT_GPU = 1 };
enum { MFFT_WAIT_BLOCK = 0, MFFT_WAIT_SPIN = 1 };

/* Device, kernels and queue; 0 on success, otherwise a message in err. */
int mfft_init(char *err, size_t err_size);
const char *mfft_device_name(void);

/* Plan for a C-order d0 x d1 x d2 array (d2 contiguous), cached per shape and
   sign; NULL when a dimension is unsupported. */
void *mfft_plan(int d0, int d1, int d2, int sign);

/* Transforms x (interleaved re, im FP64) in place. The input is scaled by an
   exact power of two so that max |x| < 1, and the result scaled back. Returns 0
   on success; 1 when the input is outside the envelope (non-finite, max |x| >=
   2^1000, or 0 < max |x| < 2^-900; x untouched); -1 on a GPU error (x
   untouched). */
int mfft_execute(void *plan, double *x, int convert, int wait, struct mfft_timing *t);

#endif

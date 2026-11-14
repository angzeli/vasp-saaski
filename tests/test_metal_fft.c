/* v0.7 GPU FFT (bench/metal_fft.m) against an independent direct DFT and
 * against FFTW (FFTW_ESTIMATE), on 2-, 3- and 5-smooth 3D shapes, both signs,
 * both conversion paths and both wait paths. Also: repeated calls are bitwise
 * identical, inputs outside the envelope are refused untouched, and
 * unsupported shapes get no plan. The tolerance, fixed before the first run, is
 * a relative max error (max |err| / max |ref|) of 1e-13. */
#include <complex.h>
#include <fftw3.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "metal_fft.h"

#define TOL 1e-13

static int failures;

static void check(int ok, const char *what)
{
    if (!ok) {
        failures++;
        printf("FAIL %s\n", what);
    }
}

static uint64_t rng;
static double urand(void) /* splitmix64 -> [-1, 1) */
{
    uint64_t z = (rng += 0x9E3779B97F4A7C15ull);
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBull;
    z ^= z >> 31;
    return (double)(z >> 11) * 0x1p-52 - 1.0;
}

/* Direct DFT along one axis of a C-order array, exact-angle twiddles. */
static void dft_axis(double complex *x, const int *d, int axis, int sign)
{
    long len = d[axis], stride = 1;
    for (int i = axis + 1; i < 3; i++)
        stride *= d[i];
    long n = (long)d[0] * d[1] * d[2], lines = n / len;
    double complex *w = malloc(len * sizeof *w), *t = malloc(len * sizeof *t);
    for (long k = 0; k < len; k++) {
        double s, c;
        __sincospi(2.0 * k / len, &s, &c);
        w[k] = c + sign * s * I;
    }
    for (long l = 0; l < lines; l++) {
        double complex *v = x + (l / stride) * len * stride + l % stride;
        for (long k = 0; k < len; k++) {
            double complex acc = 0;
            for (long j = 0; j < len; j++)
                acc += v[j * stride] * w[(j * k) % len];
            t[k] = acc;
        }
        for (long k = 0; k < len; k++)
            v[k * stride] = t[k];
    }
    free(w);
    free(t);
}

static double relmax(const double *a, const double *b, size_t n)
{
    double num = 0, den = 0;
    for (size_t i = 0; i < n; i++) {
        double e = fabs(a[i] - b[i]), m = fabs(b[i]);
        num = e > num ? e : num;
        den = m > den ? m : den;
    }
    return den > 0 ? num / den : num;
}

static double worst_direct, worst_fftw;

static void case_shape(int d0, int d1, int d2, int sign, double scale)
{
    int d[3] = {d0, d1, d2};
    size_t n = (size_t)d0 * d1 * d2, nd = 2 * n;
    double *in = malloc(nd * sizeof *in), *ref = malloc(nd * sizeof *ref);
    double *fw = malloc(nd * sizeof *fw), *got = malloc(nd * sizeof *got);
    rng = (uint64_t)d0 * 1000003u + d1 * 1009u + d2 * 7u + (sign > 0);
    for (size_t e = 0; e < nd; e++)
        in[e] = urand() * scale;
    memcpy(ref, in, nd * sizeof *in);
    for (int a = 0; a < 3; a++)
        dft_axis((double complex *)ref, d, a, sign);
    memcpy(fw, in, nd * sizeof *in);
    fftw_plan p = fftw_plan_dft_3d(d0, d1, d2, (fftw_complex *)fw, (fftw_complex *)fw, sign,
                                   FFTW_ESTIMATE);
    fftw_execute(p);
    fftw_destroy_plan(p);

    char what[160];
    void *plan = mfft_plan(d0, d1, d2, sign);
    snprintf(what, sizeof what, "plan %dx%dx%d sign %d", d0, d1, d2, sign);
    check(plan != NULL, what);
    if (!plan)
        goto out;
    double *first = malloc(nd * sizeof *first);
    for (int convert = 0; convert < 2; convert++)
        for (int wait = 0; wait < 2; wait++) {
            memcpy(got, in, nd * sizeof *in);
            struct mfft_timing t;
            int status = mfft_execute(plan, got, convert, wait, &t);
            double ed = relmax(got, ref, nd), ef = relmax(got, fw, nd);
            snprintf(what, sizeof what, "%dx%dx%d sign %+d scale %g convert %d wait %d: "
                     "status %d, vs DFT %.2e, vs FFTW %.2e", d0, d1, d2, sign, scale, convert,
                     wait, status, ed, ef);
            check(status == 0 && ed <= TOL && ef <= TOL, what);
            worst_direct = ed > worst_direct ? ed : worst_direct;
            worst_fftw = ef > worst_fftw ? ef : worst_fftw;
            if (convert == 0 && wait == 0) {
                memcpy(first, got, nd * sizeof *got);
            } else if (convert == 0) {
                snprintf(what, sizeof what, "%dx%dx%d: wait paths bitwise identical", d0, d1, d2);
                check(memcmp(first, got, nd * sizeof *got) == 0, what);
            }
        }
    /* Repeat: bitwise identical. */
    memcpy(got, in, nd * sizeof *in);
    mfft_execute(plan, got, MFFT_CONVERT_GPU, MFFT_WAIT_SPIN, NULL);
    double *again = malloc(nd * sizeof *again);
    memcpy(again, in, nd * sizeof *in);
    mfft_execute(plan, again, MFFT_CONVERT_GPU, MFFT_WAIT_SPIN, NULL);
    snprintf(what, sizeof what, "%dx%dx%d: repeated calls bitwise identical", d0, d1, d2);
    check(memcmp(got, again, nd * sizeof *got) == 0, what);
    free(first);
    free(again);
out:
    free(in), free(ref), free(fw), free(got);
}

int main(void)
{
    char err[256];
    if (mfft_init(err, sizeof err)) {
        printf("FAIL: %s\n", err);
        return 1;
    }
    printf("device: %s\n", mfft_device_name());
    static const int shapes[][3] = {
        {1, 1, 8}, {2, 3, 5}, {4, 6, 10}, {8, 9, 25}, {12, 15, 16}, {5, 4, 512},
        {60, 24, 24},  /* TiO2 HSE06 exchange grid (VASP 24 24 60, C order) */
        {80, 30, 30},  /* TiO2 PBE fine grid */
        {64, 64, 64},  /* Co3O4 wavefunction grid */
    };
    for (size_t i = 0; i < sizeof shapes / sizeof shapes[0]; i++)
        for (int sign = -1; sign <= 1; sign += 2)
            case_shape(shapes[i][0], shapes[i][1], shapes[i][2], sign, 1.0);
    /* Pre-scaling: magnitudes far outside float's range. */
    case_shape(12, 15, 16, -1, 0x1p300);
    case_shape(12, 15, 16, 1, 0x1p-300);

    /* Unsupported: a factor 7, and an axis longer than 512. */
    check(mfft_plan(7, 4, 4, -1) == NULL, "factor 7 refused");
    check(mfft_plan(2, 2, 640, 1) == NULL, "axis of 640 refused");

    /* Envelope: refused, and the input left untouched. */
    void *plan = mfft_plan(4, 6, 10, -1);
    double x[2 * 240], y[2 * 240];
    for (int e = 0; e < 480; e++)
        x[e] = y[e] = urand();
    x[17] = y[17] = NAN;
    check(mfft_execute(plan, x, MFFT_CONVERT_GPU, MFFT_WAIT_BLOCK, NULL) == 1 &&
              memcmp(x, y, sizeof x) == 0, "non-finite input refused untouched");
    x[17] = y[17] = INFINITY;
    check(mfft_execute(plan, x, MFFT_CONVERT_GPU, MFFT_WAIT_BLOCK, NULL) == 1 &&
              memcmp(x, y, sizeof x) == 0, "infinite input refused untouched");
    x[17] = y[17] = 0x1p1001;
    check(mfft_execute(plan, x, MFFT_CONVERT_CPU, MFFT_WAIT_BLOCK, NULL) == 1 &&
              memcmp(x, y, sizeof x) == 0, "input >= 2^1000 refused untouched");

    printf("worst relative error: %.2e vs direct DFT, %.2e vs FFTW (tolerance %.0e)\n",
           worst_direct, worst_fftw, TOL);
    printf("%s: %d failures\n", failures ? "FAIL" : "PASS", failures);
    return failures != 0;
}

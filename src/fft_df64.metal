// v0.7 complex 3D FFT in float-float ("df64") arithmetic (#15), bench prototype.
//
// Appended at build time after zgemm_df64.metal, whose includes, df type and
// error-free transformations it uses; compiled with MTLMathModeSafe like it.
// A complex element is float4 (re.hi, re.lo, im.hi, im.lo), as in the ZGEMM path.
//
// A 3D transform is three dispatches of fft_df64_axis, one per axis. Each
// threadgroup loads `group` whole lines of the axis into threadgroup memory,
// runs a mixed-radix (4, 2, 3, 5) Stockham FFT on them, and writes them back in
// place. Unnormalised, as FFTW: X[k] = sum_j x[j] exp(sign 2 pi i j k / L).

struct FftParams {
    uint len;        // L, the axis length; 2-, 3- and 5-smooth, L * group <= 1024
    uint stride;     // element stride of the axis (product of the faster dims)
    uint lines;      // total elements / L
    uint group;      // lines per threadgroup
    uint nradix;
    uint across;     // 1: map consecutive threads across lines (strided axes)
    int sign;        // -1 or +1, as FFTW
    uint pad;
    uint radix[16];
};

static inline float4 c_add(float4 a, float4 b)
{
    df re = df_add({a.x, a.y}, {b.x, b.y}), im = df_add({a.z, a.w}, {b.z, b.w});
    return float4(re.hi, re.lo, im.hi, im.lo);
}

static inline float4 c_sub(float4 a, float4 b) { return c_add(a, -b); }

static inline float4 c_mul(float4 a, float4 b)
{
    df ar = {a.x, a.y}, ai = {a.z, a.w}, br = {b.x, b.y}, bi = {b.z, b.w};
    df re = df_add(df_mul(ar, br), df_neg(df_mul(ai, bi)));
    df im = df_add(df_mul(ar, bi), df_mul(ai, br));
    return float4(re.hi, re.lo, im.hi, im.lo);
}

// Multiplication by sign * i (exact).
static inline float4 c_rot(float4 a, int sign)
{
    return sign > 0 ? float4(-a.z, -a.w, a.x, a.y) : float4(a.z, a.w, -a.x, -a.y);
}

kernel void fft_df64_axis(device float4 *data [[buffer(0)]],
                          device const float4 *tw [[buffer(1)]],   // exp(sign 2 pi i m / L)
                          constant FftParams &p [[buffer(2)]],
                          threadgroup float4 *buf0 [[threadgroup(0)]],
                          threadgroup float4 *buf1 [[threadgroup(1)]],
                          uint tg [[threadgroup_position_in_grid]],
                          uint tid [[thread_index_in_threadgroup]],
                          uint nt [[threads_per_threadgroup]])
{
    const uint L = p.len, G = p.group, first = tg * G, total = G * L;
    for (uint e = tid; e < total; e += nt) {
        uint g = p.across ? e % G : e / L, i = p.across ? e / G : e % L, t = first + g;
        if (t < p.lines)
            buf0[g * L + i] = data[(t / p.stride) * (L * p.stride) + t % p.stride + i * p.stride];
    }
    threadgroup_barrier(mem_flags::mem_threadgroup);

    threadgroup float4 *x = buf0, *y = buf1;
    uint ns = 1;  // product of the radices already applied
    for (uint s = 0; s < p.nradix; ++s) {
        const uint r = p.radix[s], R = L / r, span = L / (ns * r), step = L / r;
        for (uint w = tid; w < G * R; w += nt) {
            const uint g = w / R, j = w % R, k = j % ns;
            threadgroup const float4 *src = x + g * L + j;
            float4 v[5];
            v[0] = src[0];
            for (uint q = 1; q < r; ++q)
                v[q] = k == 0 ? src[q * R] : c_mul(src[q * R], tw[q * k * span]);
            threadgroup float4 *dst = y + g * L + (j / ns) * ns * r + k;
            if (r == 2) {
                dst[0] = c_add(v[0], v[1]);
                dst[ns] = c_sub(v[0], v[1]);
            } else if (r == 4) {
                float4 a = c_add(v[0], v[2]), b = c_sub(v[0], v[2]);
                float4 c = c_add(v[1], v[3]), d = c_rot(c_sub(v[1], v[3]), p.sign);
                dst[0] = c_add(a, c);
                dst[ns] = c_add(b, d);
                dst[2 * ns] = c_sub(a, c);
                dst[3 * ns] = c_sub(b, d);
            } else {  // 3 or 5: direct small DFT with the table's r-th roots
                for (uint o = 0; o < r; ++o) {
                    float4 acc = v[0];
                    for (uint q = 1; q < r; ++q)
                        acc = c_add(acc, c_mul(v[q], tw[((o * q) % r) * step]));
                    dst[o * ns] = acc;
                }
            }
        }
        threadgroup_barrier(mem_flags::mem_threadgroup);
        threadgroup float4 *t = x;
        x = y;
        y = t;
        ns *= r;
    }

    for (uint e = tid; e < total; e += nt) {
        uint g = p.across ? e % G : e / L, i = p.across ? e / G : e % L, t = first + g;
        if (t < p.lines)
            data[(t / p.stride) * (L * p.stride) + t % p.stride + i * p.stride] = x[g * L + i];
    }
}

// FP64 * 2^-shift -> float-float on the GPU from the raw bits (no FP64
// arithmetic): hi takes the top 24 significand bits, lo the next 29 (rounded
// to 24), then the pair is renormalised. The host chose shift so that every
// |x| * 2^-shift < 1, and checked that x is finite. Scaled values below about
// 2^-100 lose low bits or flush (absolute error < 2^-120 of the largest).
static inline float2 split_bits(uint lo, uint hi, int shift)
{
    int e = int((hi >> 20) & 0x7ffu);
    if (e == 0)
        return float2(0.0f);
    int E = e - 1023 - shift;
    if (E < -149)
        return float2(0.0f);
    uint top = ((((hi & 0xfffffu) | 0x100000u) << 3) | (lo >> 29));
    float fh = ldexp(float(top), E - 23), fl = ldexp(float(lo & 0x1fffffffu), E - 52);
    if (hi & 0x80000000u) {
        fh = -fh;
        fl = -fl;
    }
    df s = fast_two_sum(fh, fl);
    return float2(s.hi, s.lo);
}

kernel void fft_split_f64(device const uint4 *in [[buffer(0)]],   // (re, im) as FP64 bits
                          device float4 *out [[buffer(1)]],
                          constant int2 &cs [[buffer(2)]],  // (count, shift)
                          uint gid [[thread_position_in_grid]])
{
    if (gid >= uint(cs.x))
        return;
    uint4 b = in[gid];
    out[gid] = float4(split_bits(b.x, b.y, cs.y), split_bits(b.z, b.w, cs.y));
}

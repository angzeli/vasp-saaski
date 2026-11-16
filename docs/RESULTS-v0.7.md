# v0.7 results: closing the CPU-side exploration

**Status: phase B (standalone replays) complete, 16 Nov 2026; phases C–E open.**
The decision rules below were fixed on 16 Nov 2026, before any v0.7 measurement.
Same system, host and toolchain as v0.6 (anatase TiO2, 12 atoms, 8 ranks, MacBook
Pro M3 Max). VASP is only relinked. Tracking issue: #23.

**So far.** Arm Performance Libraries' FFT runs VASP's 3D transforms **2.0–2.15×
faster** than the v0.6 setup with 8 processes, at the same accuracy. That is
1.34–1.53× ahead of the best FFTW configuration (§2.1). If VASP keeps that gain,
HSE06 fixed work projects to about 2.8–3.0× against the OpenBLAS start. None of
this is measured in VASP yet; phase D decides it.

v0.7 tests the last library-level leads on top of the v0.6 setup (DGEMV/DGEMM on
Accelerate, the FFTW plan cache, NEON FFTW). It then freezes the configuration
that v0.8 (the material series, this host) and v0.9 (the same series on an M5 Pro
Mac mini, #12) run unchanged.

## 1. Plan (fixed 16 Nov 2026)

### Aim
**About 2.5× on TiO2 HSE06 fixed work** against v0.5's OpenBLAS runs, up from
about 2.2× in v0.6 (≈14,300 s → ≈6,430 s). That needs a further ≈1.14×.

The aim is not a gate. No gate below is loosened to reach it, and settings tuned
to one system (rank count, KPAR, NCORE) do not count toward it. Converged HSE06
(projected 1.9× in v0.6) and the PBE single point (1.3×) are reported beside it,
with no target of their own.

**Where the remaining time is** (v0.6 setup, HSE06 fixed work, per rank,
estimated from the v0.5 timers and the v0.6 factors):

| Part | Share |
| --- | --- |
| FFT execution | ≈47% |
| BLAS | ≈11% |
| VASP's own code and MPI wait | ≈42% (out of scope: VASP is not recompiled, and the wait depends on the system's band count) |

FFT execution has to run ≈1.34× faster for the run to reach 2.5×.

**Projection** (from the issue estimates):

| Lead | Expected on HSE06 fixed work |
| --- | --- |
| Measured FFTW plans, if FFT runs 1.1×, 1.2× or 1.3× faster (#20) | +4.5%, +8.5% or +12% |
| NEON FFTW built for the M3 (#20) | +0–2.5% |
| Arm Performance Libraries FFT (#24) | unknown; counts only if it beats the best FFTW configuration |
| DGEMV path: entry point, interposer cost (#22) | +0.1–0.4% |
| ZGEMM and the other BLAS calls (#21) | ≈0 (a PBE and larger-cell item) |
| **Overall** | **≈2.33× (low), ≈2.44× (mid), ≈2.55× (high)** |

### Scope
As in #23. VASP is only relinked, never patched or recompiled. Only general,
library-level gains count. Every change keeps pairs `CPU A/B consistent`
(|dTOTEN|/N_atoms ≤ 1e-5 eV/atom). Settings that change results (LREAL,
PRECFOCK, NKRED, `-ffast-math`) are out. Standalone replay first, then VASP pairs
in ABBA order; one VASP run at a time, memory gate, no retries.

### Decision rules
- **FFTW: measured plans and the CPU-targeted NEON build (#20).**
  - *Standalone:* a planner flag or build is kept if its weighted execution over
    the HSE06 (H1) and PBE (A1) shapes is at least **1.05× faster** than the v0.6
    setup (NEON FFTW, `FFTW_ESTIMATE`). It is measured with 8 processes at once,
    and its maximum error against the direct DFT must stay at the v0.6 level
    (≤1e-15 relative).
  - *VASP:* at least **3% faster in both ABBA orders** on HSE06 fixed work and on
    the PBE single point, with every pair `CPU A/B consistent`. If it passes, it
    becomes the default. Measured plans come from a wisdom file made once per host
    and FFTW build; the planner flag and wisdom digest are declared per rank.
- **Arm Performance Libraries FFT (#24), time-boxed.**
  - One replay pass, about half a day including the install.
  - *Standalone:* at least **1.05× faster than the best FFTW configuration** in the
    same replay, with 8 processes and the same accuracy. It must also serve
    the interfaces the interposer and plan cache need: the legacy Fortran `dfftw_*`
    symbols, new-array execute, and `fftw_alignment_of` or an equivalent.
  - *VASP:* as for #20. Otherwise it is recorded and dropped. ArmPL's BLAS is not
    tested.
- **BLAS calls outside DGEMV/DGEMM (#21).**
  - *Standalone:* a library (OpenBLAS with each core type that runs here,
    Accelerate, BLIS) is kept for a ZGEMM shape class only if it is at least
    **1.1× faster per call** with 8 processes.
  - *VASP:* the change ships if it is **no slower** on the PBE single point in both
    ABBA orders, every pair `CPU A/B consistent`. HSE06 is not timed for it.
- **The DGEMV/DGEMM path (#22).** A hot-path change ships only if the replay shows
  at least **2% less time per call** on the hot HSE06 DGEMV shapes with 8
  processes, and results are **bitwise identical** to Accelerate's own
  `dgemv_`/`dgemm_`. It has no VASP pairs of its own. It rides in the final pairs.
- **A fair OpenBLAS baseline.** If OpenBLAS with another kernel family (see below)
  is at least 1.1× faster than its default (Neoverse-N1 kernels) on the H1 DGEMV shapes,
  one HSE06 fixed-work run on that OpenBLAS is added, and the headline is reported
  against both baselines.

### Measurement details (fixed 16 Nov 2026, before the timed replays)
- **Order and statistic.** Each replay runs every variant forward, then in
  reverse (A B C … C B A), and each step starts only on a quiet host. With 8 processes, a shape's time in one step is the median over the 8
  replicas; the slowest replica is reported beside it. A variant's time is the
  mean over its steps.
- **Weights.** The weighted speedup is Σw / Σ(w·t_variant/t_ref), with w the
  shape's rank-seconds in its census: v0.5 H1 and A1 profiles for FFT and for
  DGEMV/DGEMM, and the v0.4 censuses S1a (PBE), H1 (HSE06) and A5 (Co3O4) for
  ZGEMM. Each census keeps its top 40 shapes, which cover 91–94% of its ZGEMM time.
- **The FFTW gate applies to H1 and A1 each.** Both carry nearly all their weight
  in the 3D c2c transforms 24×24×60 and 30×30×80, which the plan cache holds.
- **Plans as the backend would use them.** The reference is the v0.6 setup:
  NEON FFTW, an ESTIMATE plan made once and reused through FFTW's new-array
  execute. Measured plans come from wisdom made once per build and flag, by one
  process on a quiet host, over the union of H1 and A1 shapes. Every timed
  replica imports it, so all 8 use the same plan, as VASP's ranks will.
- **Quiet host, recalibrated 16 Nov before any timed step.** v0.6's rule was 1-min
  load ≤ 2.0 and no process above 20% CPU. This host never meets it while idle:
  the load sits at about 2.9, and the Claude app driving this work runs at about
  26% CPU. The v0.7 rule is:
  - memory pressure normal;
  - 1-min load ≤ 3.5;
  - no process above 20% CPU except the Claude app and Claude Code. Their CPU
    share is logged with every step.

  Steps that wait longer than 10 minutes run anyway and are marked exploratory.
  The wisdom files were made under the old rule (two quiet, four busy); wisdom is
  not timed. The one replay step that ran before the change is set aside, not used.
- **Bitwise checks for #22.** `blas_replay --dump` runs one extra call per shape on
  inexact inputs, and the files are compared byte for byte.

**Found while setting up (before any timing).**
- Homebrew's OpenBLAS (0.3.34, DYNAMIC_ARCH) offers only two kernel families
  on macOS: `neoversen1` (the default) and `armv8`. `OPENBLAS_CORETYPE=VORTEX`
  maps to `neoversen1`. The other core types fall back to `armv8`. So #21's
  OpenBLAS candidate is `armv8`.
- That also bears on the fair-baseline rule. No faster OpenBLAS family exists in
  this build, so v0.5's baseline already ran the best kernels Homebrew's OpenBLAS
  has. The rule is kept with `armv8` in place of VORTEX. `armv8` is added to the
  DGEMV/DGEMM replay, and D5 runs only if it wins there by 1.1×.

### Run list
1. **Standalone replays** (no VASP):
   - `bench/fftw_replay`: planner flags (ESTIMATE, MEASURE, PATIENT) × FFTW
     builds (Homebrew, NEON v0.6, NEON for the M3, ArmPL). H1 and A1 shapes, 1
     and 8 processes, ABBA.
   - `bench/blas_replay`, ZGEMM: OpenBLAS core types, Accelerate and BLIS. TiO2
     PBE and HSE06 census shapes and the Co3O4 census, 1 and 8 processes, warm and
     cold, ABBA.
   - `bench/blas_replay`, DGEMV entry points: legacy, CBLAS, `$NEWLAPACK`, and
     through the interposer. H1 shapes, 1 and 8 processes, ABBA.
2. **VASP pairs, against the v0.6 release setup:**

   | Step | Runs | Decides |
   | --- | --- | --- |
   | D1 | PBE single point: each passing FFTW change alone, then combined, 3 pairs each | #20 (and #24) on PBE |
   | D2 | HSE06 fixed work: the combined candidate, 2 pairs, both orders | #20 (and #24) on HSE06; the headline factor |
   | D3 | PBE single point: ZGEMM routing on and off, 3 pairs | #21 |
   | D4 | One converged HSE06 run of the frozen configuration | Time to solution, replacing v0.6's 1.9× projection |
   | D5 | One HSE06 fixed-work run on OpenBLAS with `armv8` kernels, only if the baseline rule triggers | The fair baseline |

   If D2's combined candidate fails, each FFTW change is paired alone on HSE06.

### Host
MacBook Pro, Apple M3 Max (10 performance + 4 efficiency cores), 36 GiB, macOS
27.2. As in v0.6, each result also records the library versions and digests,
through the binary manifests and the replay headers.

## 2. Phase B: standalone replays (16 Nov 2026)

1 and 8 processes, each step in mirrored order. Raw data, plans and host states are
in the v0.7 workspace (`runs/*-p1`, `runs/*-p8`). Speedups are census-weighted
against the reference named in each table. "Slowest" is the slowest of 8
replicas, the one MPI ranks wait for.

**Host.** Every step started on a quiet host by the recalibrated rule (§1). About
half the steps are marked exploratory. Almost all of these come from the check
taken just after a step, which often found one or two short-lived processes above
20% CPU, most likely indexing or iCloud reacting to the new output files. The
1-process and 8-process ratios agree closely. One step (16 Nov, 10:30 UTC) ran
before the rule changed and is not used.

### 2.1 FFT (#20, #24)

Reference: NEON FFTW (v0.6 build), ESTIMATE plan made once and reused (the v0.6
setup). Measured plans come from wisdom (§1).

| Variant | H1, 1 proc | H1, 8 procs (slowest) | A1, 1 proc | A1, 8 procs (slowest) |
| --- | --- | --- | --- | --- |
| **ArmPL 26.07** | **2.11×** | **2.15× (2.22×)** | **1.95×** | **2.01× (2.01×)** |
| NEON for M3, PATIENT | 1.38× | 1.40× (1.46×) | 1.47× | 1.49× (1.50×) |
| NEON v0.6, PATIENT | 1.33× | 1.36× (1.40×) | 1.44× | 1.44× (1.45×) |
| NEON for M3, MEASURE | 1.19× | 1.22× (1.26×) | 1.26× | 1.28× (1.28×) |
| NEON v0.6, MEASURE | 1.17× | 1.20× (1.24×) | 1.27× | 1.30× (1.30×) |
| NEON for M3, ESTIMATE | 0.99× | 1.01× (1.03×) | 1.00× | 1.00× (1.00×) |
| Homebrew FFTW, ESTIMATE / MEASURE / PATIENT | 0.79 / 0.89 / 0.96× | 0.80 / 0.89 / 0.96× | 0.79 / 0.91 / 1.00× | 0.78 / 0.90 / 1.00× |

- **Accuracy:** every variant's largest error against the direct DFT is
  6.4e-16–8.7e-16, the same as the reference.
- **Weights:** both cases carry 99.7–99.9% of their weight in the 3D c2c transforms
  (24×24×60 for H1, 30×30×80 for A1). ArmPL is slower on A1's small batched
  real-to-complex transforms (0.77–1.07×), which weigh 0.1%.
- **Planning on every call** (VASP's way for the shapes the backend's cache does not
  hold): ArmPL 2.01× on A1. It re-plans 1D batches in about 4 µs, against 5–13 µs
  for FFTW ESTIMATE.
- **ArmPL ignores FFTW's planner flags and wisdom.** Its wisdom export is a stub,
  and `FFTW_WISDOM_ONLY` returns a plan anyway. So it was replayed as one variant.
- **Interfaces:** ArmPL exports every symbol the backend needs: the legacy Fortran
  `dfftw_*`, the new-array execute functions and `fftw_alignment_of`.

**Decisions (standalone gates, 8 processes, H1 and A1 each):**
- **ArmPL (#24): passes.** It is 1.53× (H1) and 1.34× (A1) faster than the best FFTW
  configuration (NEON for M3, PATIENT), against a gate of 1.05×. It goes on to
  phase C (a `libfftw3` shim, §3) and the VASP pairs.
- **Measured plans (#20): pass.** PATIENT with wisdom gives 1.36× and 1.44×, MEASURE
  1.20× and 1.30×. PATIENT is the FFTW candidate, kept as the fallback if ArmPL
  fails in VASP.
- **NEON FFTW built for the M3 (#20): fails.** Alone it gives 1.00–1.01×. On top of
  PATIENT it adds 3.5% (1.40 against 1.36, 1.49 against 1.44), below the 5% gate.
  Recorded as not worth it.

### 2.2 The DGEMV/DGEMM path (#22)

Reference: Accelerate's legacy `dgemv_`/`dgemm_`, called directly. Weighted over the
v0.5 H1 shapes. Warm: the same matrix every call. Cold: matrices cycled through a
256 MB pool.

| Variant | 1 proc, warm / cold | 8 procs, warm (slowest) | 8 procs, cold (slowest) |
| --- | --- | --- | --- |
| Accelerate CBLAS | 0.999 / 1.033× | 1.003× (0.93×) | 0.954× (0.96×) |
| Accelerate `$NEWLAPACK` | 0.969 / 1.025× | 0.984× (0.89×) | 0.915× (1.00×) |
| Through the interposer (current route) | 0.979 / 0.921× | 0.980× (0.86×) | 0.830× (0.88×) |
| OpenBLAS, default (`neoversen1`) | 0.092 / 0.141× | 0.148× (0.18×) | 0.280× (0.50×) |
| OpenBLAS, `armv8` | 0.093 / 0.141× | 0.148× (0.18×) | 0.277× (0.48×) |

- **Bitwise:** on inexact inputs, all 33 results (11 shapes × CBLAS, `$NEWLAPACK`,
  interposer) are byte-identical to the legacy entry's.
- **`$NEWLAPACK`'s DGEMM** is 13–18% slower on the small transposed shapes
  (25×88, 9×112).
- **An early quick check** (one process, 5 reps) had suggested CBLAS 1.6× faster.
  That was the legacy entry's first, cold measurement, and the replay does not
  confirm it.

**Decisions:**
- **A different Accelerate entry point: not worth it.** No entry beats the legacy
  one, with 1 or 8 processes.
- **The interposer's hot path: goes to phase C.** Its cost is 2% per call warm, and
  up to 17% cold on the hottest shapes (the noisiest steps in phase B). That is
  more than its forwarding work explains. A trimmed hot path is built and replayed
  against the direct call. It ships only under #22's gate (≥2% less time per call,
  8 processes, bitwise unchanged).
- **Fair baseline: not triggered.** OpenBLAS's `armv8` family is no faster than its
  default on the H1 DGEMV shapes (1.00–1.01×). So v0.5's OpenBLAS baseline used the
  fastest kernels Homebrew's OpenBLAS has, and D5 is not run.

### 2.3 ZGEMM and the other BLAS calls (#21)

Reference: Homebrew OpenBLAS, default kernels. Weighted per census.

| Census | Mode | OpenBLAS `armv8`, 1 / 8 procs | Accelerate, 1 / 8 procs | BLIS 2.1, 1 / 8 procs |
| --- | --- | --- | --- | --- |
| TiO2 PBE (S1a) | warm | 0.99 / 1.00× | 0.67 / 0.67× | 0.63 / 0.66× |
| | cold | 1.04 / 0.99× | 0.75 / 0.78× | 0.67 / 0.69× |
| TiO2 HSE06 (H1) | warm | 0.98 / 1.00× | 0.69 / 0.70× | 0.65 / 0.66× |
| | cold | 1.05 / 1.00× | 0.79 / 0.83× | 0.71 / 0.71× |
| Co3O4 (A5) | warm | 0.99 / 1.00× | 0.92 / 0.52× | 0.70 / 0.47× |
| | cold | 1.01 / 1.00× | 1.01 / 0.59× | 0.73 / 0.46× |

- **By shape, Accelerate splits cleanly** (8 processes, warm and cold):
  - **Thin band blocks, n = 8:** 0.5–0.9×. These are most of every census's ZGEMM
    time.
  - **Thicker products, n ≥ 24 and m ≥ 32:** faster on every such shape:

    | Shape | Accelerate |
    | --- | --- |
    | 256×248×248 | 3.2× |
    | 151×248×248 | 3.1–3.5× |
    | 256×56×56 | 2.5–2.7× |
    | 80×56×56 | 1.8–2.1× |
    | 86×248×248 | 1.9× |
    | 56×24×592, 32×32×592 | 1.16–1.28× |

  - **m = 17:** 0.98–1.02×.
- **With 8 processes Accelerate's thin-block ZGEMM gets worse** (Co3O4 0.52×, against
  0.92× with one). The 8 replicas share the cores' matrix units.
- **Threads:** a check during the replay showed one thread per process for both
  Accelerate and OpenBLAS (`VECLIB_MAXIMUM_THREADS=1`, `OPENBLAS_NUM_THREADS=1`).

**Decisions:**
- **Library for the BLAS calls outside DGEMV/DGEMM: OpenBLAS's default stays.**
  `armv8` is at parity, and BLIS and Accelerate are slower overall.
- **ZGEMM routed by shape: goes to phase C.** The class n ≥ 24, m ≥ 32 passes the
  standalone gate (≥1.1×, 8 processes) on every shape, in both modes. These shapes
  hold about 10% of the ZGEMM time in every census: 9.6% for PBE, 11.2% for HSE06
  and 10.4% for Co3O4. ZGEMM is about 10% of a TiO2 PBE run, about 8% of the Co3O4
  run and almost none of HSE06. So the expected gain is about 0.5% on PBE and on
  Co3O4, and nothing on HSE06. Its role is the one #21 set:
  the configuration never loses to the slower library on larger cells. The exact
  boundary is fixed in phase C from these shapes, before the PBE pairs.

## 3. Next

- **Phase C:**
  - ArmPL through a `libfftw3` shim. ArmPL loads privately (`RTLD_LOCAL`) and only
    its FFTW entry points are forwarded, so its BLAS/LAPACK cannot bind VASP's calls
    under Open MPI's flat namespace.
  - PATIENT plans with a wisdom file in the plan cache, as the fallback.
  - A trimmed DGEMV/DGEMM hot path, replayed under #22's gate.
  - The ZGEMM shape rule.
- **Phase D:** the VASP pairs in the run list (§1).

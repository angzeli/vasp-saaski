# v0.7 results: closing the CPU-side exploration

**Status: complete, 16–17 Nov 2026.** E1, the converged run, is deferred to v0.8 (§1, amended run list).
The decision rules below were fixed on 16 Nov 2026, before any v0.7 measurement.
Same system, host and toolchain as v0.6 (anatase TiO2, 12 atoms, 8 ranks, MacBook
Pro M3 Max). VASP is only relinked. Tracking issue: #23.

**Result.** v0.7 adds Arm Performance Libraries' FFT, loaded behind a `libfftw3`
shim, and routes large ZGEMM calls to Accelerate. Everything else stays as in v0.6.
- **HSE06 fixed work:** 1.24× faster than v0.6 (1.235–1.252×, 3 of 3 pairs). That
  is **about 2.7×** against the v0.5 OpenBLAS start (≈14,300 s → 5,191–5,273 s),
  across sessions, so **the 2.5× aim is met**.
- **PBE single point:** 1.11× against v0.6, and **1.40–1.41× against the v0.5 start**
  measured in one session (E2).
- **Converged HSE06 (projection):** about 2.4–2.5× against T1. It is measured in
  v0.8.
- **Accuracy:** every pair is `CPU A/B consistent`. With everything off, the
  interposer costs at most 0.5% against stock VASP (E3), so the baseline is fair.

In the replays, ArmPL ran VASP's 3D transforms 2.0–2.15× faster than the v0.6 setup
with 8 processes, at the same accuracy, 1.34–1.53× ahead of the best FFTW
configuration (§2.1). The frozen configuration is in §6.2.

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

   **Amended 16 Nov 2026, before any of the runs below.** D2 has 3 pairs (n = 3 per
   condition), not 2. D4 moves to phase E, which adds two baselines, and the release
   writing becomes phase F. No gate changes.

   | Step | Runs | Gives |
   | --- | --- | --- |
   | E1 | One converged HSE06 run of the frozen configuration, set up as v0.6's T1/T2 (n = 1) | Time to solution, replacing v0.6's 1.9× projection |
   | E2 | PBE single point: the v0.5 OpenBLAS start (`v06a-off`, as T1) against the frozen configuration, 3 pairs | The PBE headline, measured in one session rather than as a product of factors |
   | E3 | PBE single point: stock VASP (the port's own `vasp_std`, OpenBLAS and Homebrew FFTW linked directly, no `libvmb`) against `v06a-off`, 3 pairs | Whether the interposer with everything off runs at the stock build's speed, so either can be the baseline |

   The converged triplicate for the manuscript (baseline against the frozen
   configuration, n = 3 each) is v0.8 work.

   **Amended 17 Nov 2026, after E2 and E3.** E1 moves to v0.8, which runs the
   converged triplicate in one session anyway. A single cross-session run would not
   be the headline. v0.7 gives the converged figure as a projection only (§6.1).
   No gate changes.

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

## 3. Phase C: implementation (16 Nov 2026)

- **ArmPL behind a `libfftw3` shim (#24), commit b22bbe8.**
  - **Build:** `scripts/armpl-fftw-shim.c`, built with `make armpl-fftw ARMPL=...`. It
    loads ArmPL privately (`RTLD_LOCAL`) and defines only the 13 FFTW entry points
    libvmb's interposer forwards to, each a plain forward to ArmPL's own.
  - **Tests:** `make test-armpl` checks that:
    - every census transform shape gives bit-identical results through the
      interposer (plan cache on) and the shim, against ArmPL's `dfftw_*` called
      directly;
    - no BLAS/LAPACK symbol binds to ArmPL;
    - the new rank-report field `fft_library` names `libfftw3.dylib` and
      `libarmpl_lp64.dylib`.
  - **Provenance:** `relink.txt` records ArmPL's path and SHA-256, and the shim's
    source digest.
- **PATIENT wisdom in the plan cache (#20 fallback): deferred** (user decision, 16
  Nov). It is built only if ArmPL fails in VASP.
- **Trimmed DGEMV/DGEMM hot path (#22): built, then reverted after failing its gate.**
  - **Change (b22bbe8):** after the first call (with profiling off), `dgemv_`/`dgemm_`
    are one load and a tail call to Accelerate. Before, each call went through
    `pthread_once`, a profile-level call and a 256-byte stack frame.
  - **Checks:** results were bitwise identical on inexact inputs (11 of 11 shapes),
    and `make test` passed.
  - **Gate:** failed in the replay in §3.1.
- **ZGEMM shape route (#21).**
  - **Rule, fixed here before the PBE pairs:** CPU ZGEMM calls with **n ≥ 24, m ≥
    32 and k ≥ 56** go to Accelerate, the rest to OpenBLAS. These are the measured
    class with its measured edges: every winning census shape had k ≥ 56, and the
    m = 17 shapes were at parity.
  - **Controls and evidence:** `VMB_ZGEMM_ROUTE=off|shape`, build default
    `ZGEMM_ROUTE_DEFAULT` (0 until the PBE pairs decide). Declared per rank as
    `zgemm_route`, with the number of calls routed.
  - **Tests:** `tests/test_zgemm_route.c`, run with the route on and off. Each call
    is bit-identical to the library the rule names, and the two libraries agree to
    ≤6e-15 on the boundary shapes.
  - **Not replayed again through the interposer:** the route calls the same
    library functions bit for bit, so its per-call speed is the direct replay's
    (§2.3) plus the interposer's few nanoseconds. The PBE pairs (D3) are its test.

### 3.1 Replay: the trimmed hot path (16 Nov, 14:05–14:36 UTC)

Three variants in mirrored order, on the H1 DGEMV/DGEMM shapes: Accelerate's
`dgemv_`/`dgemm_` called directly, the current interposer (`vmb_blas.c` as in
v0.6.0) and the trimmed one (b22bbe8). Weighted speedup against the direct call:

| Variant | 1 proc, warm / cold | 8 procs, warm (slowest) | 8 procs, cold (slowest) |
| --- | --- | --- | --- |
| Current interposer | 0.829 / 0.919× | 0.981× (1.005×) | 1.231× (0.926×) |
| Trimmed interposer | 0.814 / 0.944× | 0.995× (0.984×) | 1.144× (0.969×) |

- **The replay cannot resolve the interposer's cost.**
  - **The gaps change sign between conditions.** The interposer is 17–19% slower
    than the direct call with one process, warm. With 8 processes, cold, it comes
    out 14–23% faster.
  - **They change between sessions.** Phase B had the current interposer at 0.979×
    in the same 1-process warm condition; here it is 0.829×.
  - **They are far larger than the work involved.** Forwarding costs a few
    nanoseconds, against calls of 0.4–7 µs.

  So these differences come from something other than the forwarding, plausibly
  code layout in the two replay binaries and where the scheduler places the
  replicas. v0.6's VASP pair remains the best bound: direct Accelerate against the
  interposer route, 1.002× on HSE06 fixed work.
- **Gate (#22: ≥2% less time per call with 8 processes, on the hot shapes):
  fails.** Against the current interposer, the trimmed path is 1.4% faster warm
  (median) and slower warm (slowest replica). Cold it is slower (median) and 4.6%
  faster (slowest). Results were bitwise unchanged throughout.
- **Decision:** the v0.6 DGEMV/DGEMM path stays. `src/vmb_blas.c` is restored to
  v0.6.0's, and #22 is closed with all its leads recorded as not worth it.
- **The interposer's cost earlier in phase B** (2% warm, up to 17% cold) is the
  same artefact, not a per-call cost.

## 4. Phase D: VASP pairs (16 Nov 2026)

Binaries are relinked from commit 0ce7e30 (clean) and pinned by reviewed manifests:
- `v06r-neon`: the v0.6 release setup, the reference;
- `v07-armpl`: ArmPL behind the shim, route off;
- `v07-armpl-zroute`: ArmPL with the ZGEMM route on (`ZGEMM_ROUTE_DEFAULT=1`), the
  final candidate.

Each run's rank reports declare its DGEMV/DGEMM library, plan cache, FFT backend and
route, and the chain stops on any mismatch. 8 ranks, TiO2 (12 atoms).

### 4.1 D1: ArmPL on the PBE single point (#20, #24)

LOOP+ in seconds; speedup = reference / ArmPL. Each pair is `CPU A/B consistent`
(dTOTEN = 0, forces identical); 16 SCF steps in every run.

| Pair (order) | v0.6 reference | ArmPL | Speedup |
| --- | --- | --- | --- |
| 1 (ref, ArmPL) | 30.72 | 27.63 | 1.112× |
| 2 (ArmPL, ref) | 30.53 | 27.60 | 1.106× |
| 3 (ref, ArmPL) | 30.70 | 27.63 | 1.111× |

- **Gate (≥3% in both orders): passes on PBE.** The spread is under 0.6%, against
  an 11% gap. The 1-minute load at each launch (3.7–11.5) is the previous run's 8
  ranks still in the average.
- **Smaller than the replay predicts.** The census-weighted replay gave about
  1.24× on PBE. The plan cache already served about 37,000 hits per rank, so
  planning is not the difference. Plausibly the replay's transforms run alone,
  while in VASP they share the caches and memory bandwidth with the rest of the
  step.

### 4.2 D3: the ZGEMM shape route on the PBE single point (#21)

Both binaries use ArmPL; speedup = route off / route on. The route sends 2,250
calls per rank to Accelerate. Each pair is `CPU A/B consistent` (dTOTEN = 0, forces
identical).

| Pair (order) | Route off | Route on | Speedup |
| --- | --- | --- | --- |
| 1 (off, on) | 27.60 | 27.52 | 1.003× |
| 2 (on, off) | 27.67 | 27.47 | 1.007× |
| 3 (off, on) | 27.52 | 27.54 | 0.999× |

- **Gate (no slower in both orders): passes.** Both orders average at least 1.0×.
  The 0.4% mean is close to §2.3's expected 0.5%.
- **Decision:** the route becomes the default (`ZGEMM_ROUTE_DEFAULT=1`, set in the
  Makefile with the release). The final candidate is `v07-armpl-zroute`.
  `VMB_ZGEMM_ROUTE=off` restores OpenBLAS for every ZGEMM.

### 4.3 D2: HSE06 fixed work, final candidate against v0.6

3 pairs, both orders, restarted from the v0.4 H1b WAVECAR. The first run doubles as
a trial: v0.7, then v0.6, then v0.6 and v0.7, then v0.7 and v0.6.

- **Trial (v0.7):** 5,191 s, against 6,380–6,487 s for v0.6's release runs R2/R3
  on the same case (1.23–1.25×, across sessions). `CPU A/B consistent` against R2
  (dTOTEN 8e-9 eV/atom, forces identical).
- **Pair 1:** v0.6 reference 6,499 s, so **1.252×**, `CPU A/B consistent`.
  - **The reference's second SCF step was 4% slower than its first** (2,114 s
    against 2,033 s), while R2/R3's steps agree to 0.4%.
  - **Likely cause:** WindowServer was at 27% CPU and an animated wallpaper at
    about 11%, which breaks the quiet rule.
  - **Effect:** it slows the reference, so it can flatter the pair by up to about
    1.5%. The remaining pairs decide whether the pair is kept in the headline.
- **Pairs 2 and 3:**

  | Pair | Order | v0.6 (s) | v0.7 (s) | Speedup | dTOTEN (eV/atom) |
  | --- | --- | --- | --- | --- | --- |
  | 1 | v0.7, v0.6 | 6,499.0 | 5,191.0 | 1.252× | 5.8e-9 |
  | 2 | v0.6, v0.7 | 6,492.2 | 5,257.8 | 1.235× | 1.75e-8 |
  | 3 | v0.7, v0.6 | 6,510.8 | 5,273.2 | 1.235× | 6.7e-9 |

  All three pairs are `CPU A/B consistent`, and forces are identical.
- **Host noise:** iCloud sync was busy from pair 2 on. At the end of each run,
  fileproviderd was at 57–90% CPU and cloudd at 30–64%. That is host noise, as for
  every run in this workspace. It slowed both sides: v0.7's steps rose from
  1,594 s to 1,614–1,624 s, and v0.6's from 2,068 s to 2,078 s. Pairs 2 and 3 agree
  to 0.01%.
- **Pair 1 is kept.** Its reference (6,499 s) lies between pair 2's and pair 3's, so
  the disturbance cost it about 0.1%, not the 1.5% bound. Its higher figure comes
  from the trial's quiet v0.7 run.
- **Decision: #20's gate passes on HSE06** (≥3% in both orders, every pair
  consistent). With D1 and D3, ArmPL and the ZGEMM route make up the frozen
  configuration (`v07-armpl-zroute`).
- **Headline (fixed work):** 1.235–1.252× against v0.6, mean 1.241×.
  - v0.7's three runs take 5,191–5,273 s, against about 14,300 s for the v0.5
    OpenBLAS start: **2.71–2.75×**, across sessions.
  - E2 measures the same start against v0.7 in one session, on PBE.

## 5. Phase E: baselines and the converged run (17 Nov 2026)

All runs are the PBE single point (16 SCF steps, converged), 8 ranks, A B B A A B.
Times are VASP's `LOOP+`; whole-job wall times are in brackets.

### 5.1 E2: the v0.5 OpenBLAS start against the frozen configuration

v06a-off (OpenBLAS, no plan cache, Homebrew FFTW: the start behind v0.6's T1)
against v07-armpl-zroute, 08:24–08:28 UTC.

| Pair | Order | v0.5 start (s) | v0.7 (s) | Speedup |
| --- | --- | --- | --- | --- |
| 1 | start, v0.7 | 39.03 (40.40) | 27.75 (29.45) | 1.406× (1.372×) |
| 2 | v0.7, start | 38.98 (40.24) | 27.62 (29.17) | 1.412× (1.379×) |
| 3 | start, v0.7 | 38.82 (40.06) | 27.64 (29.30) | 1.404× (1.367×) |

- Every pair is `CPU A/B consistent`, with identical energies and forces.
- **1.40–1.41× in one session.** That agrees with the product of the separate
  factors (about 1.3× for v0.6, then 1.11× for v0.7, §4.1).
- The whole-job factor is lower (1.37–1.38×), because start-up and file input/output
  take a fixed 1.3–1.7 s that the libraries don't change.

### 5.2 E3: stock VASP against the interposer with everything off

The port's own `vasp_std` (OpenBLAS and Homebrew FFTW linked directly, no libvmb)
against v06a-off, 08:29–08:34 UTC. Judged with `compare_runs.py --no-backend off`.

| Pair | Order | Stock (s) | v06a-off (s) | Stock ahead by |
| --- | --- | --- | --- | --- |
| 1 | stock, off | 38.72 (40.10) | 38.90 (40.19) | 0.47% |
| 2 | off, stock | 38.79 (40.02) | 38.95 (40.38) | 0.40% |
| 3 | stock, off | 38.79 (40.05) | 38.80 (40.05) | 0.04% |

- Every pair is `CPU A/B consistent`, with identical energies and forces.
- **The interposer costs at most 0.5% with everything off.** v06a-off is a fair
  stand-in for stock VASP, so the v0.5 start stands as the baseline. Against stock,
  E2's factor would be at most 0.5% lower, about 1.40×.
- **Launcher note:** the first E3 launch was refused before VASP started. The private
  runner copy holds no stock binary, so stock runs now go through the port's own
  runner, whose scripts are identical.

### 5.3 E1: deferred to v0.8

The first attempt (00:41 UTC) was stopped by SIGTERM after 4 h 02 min. The chain was
a background task of the agent's session, and the app shut that session down after
4 h idle. The 7 SCF steps it completed took 1,615–1,627 s each, as in fixed work,
but a stopped run is not a result. From then on, chains run in their own process
session. E1 is deferred to v0.8 (§1, amended run list).

## 6. Phase F: release (17 Nov 2026)

**The code change.** `ZGEMM_ROUTE_DEFAULT=1` in the Makefile (commit `8dd290a`), so
the shape route is on by default; `VMB_ZGEMM_ROUTE=off` restores OpenBLAS.
- The GPU safety suite (`test_zgemm`) keeps OpenBLAS as its CPU reference, so
  `make test` runs it with the route off. `test_zgemm_route` checks the route under
  both settings.
- `tests/test_profile_route.py` tests the new default and the explicit off setting.

**Tests.** All pass:
- `make test`: ZGEMM 138 cases, the route under both settings, the Fortran and
  Accelerate ABI tests, `test_blas_fftw`, and the Python suites;
- `make test-armpl`;
- `tests/test_compare_runs.py`, 31 cases.

**Release candidate `v07r`.** Built from `8dd290a` (clean tree) with no flag on the
command line, relinked on the ArmPL shim and pinned by a reviewed manifest. Smoke
runs on a busy host, so their times are not measurements:
- si2 on one rank: complete;
- PBE single point on 8 ranks: 31.0 s, with energies and forces identical to E2's
  `v07-armpl-zroute` runs. The run is `CPU A/B consistent`, with the same 37,092
  cache hits and 2,250 routed ZGEMM calls per rank.

Every rank declares Accelerate, the plan cache, ArmPL behind the shim, and the shape
route.

### 6.1 Headline

| Case | v0.5 OpenBLAS start | v0.6 setup | v0.7 | v0.7 against the start |
| --- | --- | --- | --- | --- |
| HSE06 fixed work | 14,112–14,514 s (v0.5: H7, H10, H2) | 6,380–6,511 s (R2, R3, D2) | 5,191–5,273 s (D2) | **about 2.7×**, across sessions |
| PBE single point | 38.8–39.0 s (E2) | — | 27.6–27.8 s (E2) | **1.40–1.41×**, one session |
| Converged HSE06 | 52,056 s (T1) | ≈27,000 s (projected, v0.6 §6) | ≈21,100–21,500 s (projected) | **about 2.4–2.5×**, projected |

- **The factors multiply as expected.** From same-session pairs:
  - HSE06: 2.19 (v0.6) × 1.24 (v0.7) = 2.72;
  - PBE: 1.25 × 1.11 = 1.39, against 1.40–1.41× measured directly in E2.
- **The converged projection** takes T1's 12 SCF steps at v0.7's 1,595–1,627 s per
  step, plus about 2,000 s for initialisation and the forces (from D2's `LOOP+`).
  The stopped E1 attempt's steps fall in that range.
- **Whole-job times are a little lower.** VASP's start-up and file input/output
  take a fixed few seconds: 1.37–1.38× on PBE, against 1.40–1.41× from `LOOP+`. On
  HSE06 they are negligible.

### 6.2 The frozen configuration (input to v0.8 and v0.9)

| Part | Frozen choice | Identity |
| --- | --- | --- |
| VASP | 6.6.1 `vasp_std`, the port's 321 objects, relinked only | port build `std` |
| Toolchain | GCC 16.1.0, Open MPI 5.0.9, ScaLAPACK 2.2.3 (Homebrew) | port `toolchain-defaults.txt` |
| libvmb | commit `8dd290a`, every default | source digest `508918f8…`, `libvmb.a` `fbc0194a…` |
| DGEMV, DGEMM | Accelerate (`VMB_DBLAS_LIBRARY=accelerate`) | macOS 27.2 |
| ZGEMM | n ≥ 24, m ≥ 32, k ≥ 56 to Accelerate, the rest to OpenBLAS (`VMB_ZGEMM_ROUTE=shape`) | |
| Other BLAS, LAPACK | OpenBLAS 0.3.34 (Homebrew), default kernels | |
| FFT | ArmPL 26.07 (flang-22 build) behind the `libfftw3` shim, `FFTW_ESTIMATE` plans reused by the plan cache (`VMB_FFTW_PLAN_CACHE=1`) | `libarmpl_lp64.dylib` `2af76452…`; shim `0837f0b6…`, source `0804aee8…` |
| Relink | `make armpl-fftw ARMPL=… ARMPL_PREFIX=DIR`, then `scripts/relink-vasp.sh --fftw-prefix DIR` | manifest `v07r` `03de9c3b…` |

Run settings (ranks, NCORE, KPAR) belong to each system, not to the configuration. On
the Mac mini (v0.9) the same versions are installed, and new digests are recorded.

**Fallback without ArmPL:** the v0.6 NEON FFTW with the plan cache (`v06r-neon`'s
FFT). PATIENT wisdom (1.36–1.44× in the replay, §2.1) is the documented next step
there, not yet implemented.

## 7. Limitations

- One system (TiO2, 12 atoms), one host (M3 Max), 8 ranks, NCORE 1, KPAR 1. The
  material series and the second host are v0.8 and v0.9 (#12).
- **Across sessions:** the HSE06 headline against the v0.5 start. Every decision,
  and the PBE headline, rests on same-session pairs.
- **Projected, not measured:** the converged HSE06 figure (§6.1). It is measured in
  v0.8.
- **ArmPL is a separate download under Arm's licence**, not redistributed here. It
  ignores FFTW's planner flags and wisdom.
- **VASP gains less from ArmPL than the replay predicts:** 1.11× on PBE, against
  1.24×. Plausibly the transforms share caches and memory bandwidth with the rest of
  the step; this was not investigated.
- **The ZGEMM route changes results in the last bits,** as Accelerate's DGEMV/DGEMM
  did in v0.6. Every pair stays `CPU A/B consistent`.
- **iCloud sync was busy during D2's pairs 2 and 3, and during E2.** It slowed both
  sides of each pair and changes no decision.

## 8. Next (v0.8)

v0.8 benchmarks the frozen configuration on this host:
- the material series;
- the converged TiO2 HSE06 triplicate: the v0.5 start against v0.7, n = 3 each, in
  one session, timed end to end;
- every long chain runs in its own process session.

v0.9 repeats the series on the M5 Pro Mac mini (#12). The GPU track stays deferred
(#13–#19).

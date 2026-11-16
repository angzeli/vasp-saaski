# v0.7 results: closing the CPU-side exploration

**Status: planned.** The decision rules below were fixed on 16 Nov 2026, before any
v0.7 measurement. Same system, host and toolchain as v0.6 (anatase TiO2, 12 atoms,
8 ranks, MacBook Pro M3 Max). VASP is only relinked. Tracking issue: #23.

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

## 2. Results

Not yet measured.

# v0.6 results: baselines, time to solution, and FFTW

**Status: complete** (runs 13–16 Nov 2026). The decision rules below were written
on 13 Nov, before the timed VASP runs. Same system, host and toolchain as v0.5
(anatase TiO2, 12 atoms, 8 ranks, MacBook Pro M3 Max). v0.6 is CPU-only.

**Headline.** With the v0.6 defaults (DGEMV/DGEMM on Accelerate, the FFTW plan
cache) and the NEON build of FFTW, TiO2 HSE06 fixed work runs **about 2.2× faster**
than the OpenBLAS starting point (6,380–6,487 s against about 14,300 s), with
results that match (§6). Converged HSE06, measured on the Accelerate route alone,
reaches its result **1.51× faster** (§3). The full setup projects to about 1.9×.
VASP is unchanged: every binary is a relink of the same 321 objects.

| Question | Answer |
| --- | --- |
| Can VASP be linked directly against Accelerate? (#9) | **Yes, with two fixes.** `zdotc_`/`cdotc_` crash (f2c convention) and need a shim; and with Open MPI's flat namespace, Accelerate must load before ScaLAPACK, or VASP silently runs OpenBLAS (§2) |
| Direct link against the interposer route (#9) | **Equivalent on HSE06** (1.002× in the clean pair), **9% slower on PBE** (0.906–0.911×). Accelerate's ZGEMM is 1.3–1.5× slower than OpenBLAS's on TiO2's shapes (§2). **The interposer route stays recommended.** |
| Converged HSE06, time to solution (#10) | **1.51× faster on the Accelerate route** (14.5 h → 9.6 h). Both converge in 12 SCF steps to the same energy, forces and band edges: `CPU A/B consistent`. **Accelerate is the default for DGEMV/DGEMM from v0.6** (§3) |
| FFTW plan cache (#8) | **1.12× on HSE06** (1.114×, 1.130×) and **1.05× on PBE** (quiet rerun), results unchanged. **On by default from v0.6** (§4) |
| FFTW built with NEON | Homebrew's FFTW has no SIMD on Apple Silicon. A NEON build is **1.11× faster on HSE06** (1.128×, 1.086×) and **1.15× on PBE**, results unchanged, and keeps its gain with the plan cache on (1.113×). **Recommended FFTW from v0.6** (§5, §6) |
| The shipped setup, end to end | **About 2.2× on HSE06 fixed work, about 1.3× on PBE**, against v0.5's OpenBLAS runs (§6) |

**Scope, frozen on 14 Nov 2026** (during phase B, before any phase B–D pair had
finished):

- **Headline results: four decisions.** The converged HSE06 pair (T1/T2), the plan
  cache on HSE06 (K1–K4), direct Accelerate against the interposer route on HSE06
  (M1–M4), and NEON FFTW on HSE06 (G1–G4). The PBE pairs back these up.
- **Supporting data only.** The quiet PBE plan-cache rerun (Q1–Q6) and the
  8-process BLAS replay run because they were already queued, but no decision
  depends on them.
- **No new experiments in v0.6,** whatever the results suggest. In particular, a
  converged HSE06 run on the direct binary, if direct linking wins, moves to v0.7.
  So do ScaLAPACK built on Accelerate and a second system.
- **Added after the freeze, and labelled as such:**
  - phase E, a standalone ZGEMM replay, to explain the direct link's PBE result
    (§2);
  - phase F, the release candidates: `make test`, smoke runs, and an HSE06 pair of
    NEON against Homebrew FFTW with the plan cache on (§6). This one was added at
    the user's request; it measures the setup v0.6 recommends.

  Neither changes a decision.

## 1. Decision rules (fixed before the timed runs)

- **Direct Accelerate (D) against the interposer route (I),** HSE06 fixed work, D I I D:
  - D faster by more than 3% in both pairs: recommend direct linking; the
    interposer stays for evidence, profiling and the plan cache.
  - Within 3%: equivalent; the interposer route stays the recommended one, as it
    carries per-rank evidence of the library used.
  - D slower: the interposer route is recommended; record why.
- **Converged HSE06 (T1 OpenBLAS, T2 Accelerate route):** both must converge and be
  `CPU A/B consistent`. If their SCF step counts differ by more than one, report
  time per step beside time to solution. If this holds, Accelerate becomes the
  default for DGEMV/DGEMM.
- **FFTW plan cache:** a gain of at least 1% in both HSE06 ABBA pairs, with results
  unchanged: keep it and turn it on by default. Below 1%: remove the cache code.
- **NEON FFTW:** at least 3% end to end in both orders, `CPU A/B consistent`:
  document the NEON build as the recommended FFTW.
- All pairs: `compare_runs.py` must class them `CPU A/B consistent`
  (|dTOTEN|/N_atoms ≤ 1e-5 eV/atom); one VASP run at a time, memory gate, no retries.

## 2. Linking VASP directly against Accelerate (#9): ABI and link order

**ABI.** `vasp_std` imports 72 BLAS/LAPACK symbols; Accelerate exports all but
`dlasrt2_` and `iceil_`, which come from ScaLAPACK. The value-returning ones were
called from gfortran exactly as VASP declares them (`tests/test_accelerate_abi.f90`,
in `make test`):

| Functions | OpenBLAS | Accelerate (legacy interface) | Accelerate + shim |
| --- | --- | --- | --- |
| `ddot dasum dnrm2 dzasum zlange idamax izamax ilaenv` | ok | ok | ok |
| `zdotc cdotc` | ok | **segfault** | ok |

Accelerate's legacy Fortran BLAS returns complex results through a hidden first
argument (the f2c convention); gfortran expects them in registers.
`scripts/accelerate-shim.c` defines both through `cblas_*dotc_sub`. The
`ACCELERATE_NEW_LAPACK` symbols cannot be reached by relinking existing objects, so
the legacy interface is what a relinked VASP gets.

**Link order.** Open MPI's `mpifort` links with `-flat_namespace`, so each BLAS
reference resolves at run time to the first loaded image that defines it.
Homebrew's ScaLAPACK loads OpenBLAS itself. With `-framework Accelerate` on the
link line in the usual place, the gfortran driver moves it after ScaLAPACK, and a
sampled rank of the PBE single point spent all its BLAS time in OpenBLAS (155
samples in `libopenblasp-r0.3.34`, none in Accelerate). Passed as
`-Wl,-framework,Accelerate` ahead of the objects, Accelerate loads first, and the
same sample shows 656 frames in Accelerate's `libBLAS` and none in OpenBLAS.
`scripts/relink-vasp.sh --direct-accelerate` builds it this way and records the
load order.

**Result agreement (PBE single point).** The direct binary gives TOTEN
−107.30644851 eV, identical to the interposer route, forces identical, stress
within 1e-5 kB: `CPU A/B consistent` (`compare_runs.py --no-backend on`).

**Timing, PBE single point** (P1–P6, 15 Nov, quiet host apart from the chain; D =
direct, I = interposer route `v06a-accel`):

| Pair | I | D | I / D |
| --- | --- | --- | --- |
| P2 / P1 | 37.2 s | 40.9 s | 0.909× |
| P3 / P4 | 37.1 s | 40.9 s | 0.906× |
| P6 / P5 | 37.4 s | 41.0 s | 0.911× |

- **Direct is about 9% slower, in every pair and both orders.** Results are
  identical (`CPU A/B consistent`, |dTOTEN| = 0, 16 SCF steps each). A sampled rank
  of each D run shows 739–795 BLAS frames in Accelerate and 0–3 in OpenBLAS, and
  only VASP's two threads, so Accelerate is not oversubscribing the cores.
- **Where the time goes: ZGEMM.** D and I both run DGEMV/DGEMM on Accelerate's
  legacy `dgemv_`/`dgemm_` and use the same FFTW; they differ only in the other BLAS
  calls, which I leaves on OpenBLAS. In the D samples, normalised to FFTW time
  (the same library on both sides), ZGEMM costs 292 samples per 1,000 FFTW
  samples, against 209 on OpenBLAS in v0.5's sampled PBE run (A9). By call site,
  `orth1` goes from 128 to 181–202 and `eddav` from 62 to 85–96. The other BLAS
  calls add about 2% to these.
- **Size check.** ZGEMM is 8.2% of a PBE rank's time on OpenBLAS (v0.4 census S1a,
  about 3.4 s). The full 3.7 s gap needs Accelerate's ZGEMM to be about 2× slower on
  these shapes. The sample ratio (1.4×) explains about 40% of it, but it compares
  two different runs, so it is only indicative. The shapes are small: 56×8×592
  (`C`/`N`) and 592×8×56, at 10–90 µs per call on OpenBLAS.
**ZGEMM measured directly (phase E, 16 Nov, added after the freeze).**
`bench/blas_replay`, which gained ZGEMM in v0.6, replayed the census shapes on both
libraries: 18 PBE shapes (S1a) and 16 HSE06 shapes (H1), each about 95% of that
case's ZGEMM time. One thread, warm and cold, ABBA. The host was quiet for every
step except one warm Accelerate step.

| Shape (PBE census, in order of time) | OpenBLAS, warm | Accelerate, warm | Accelerate / OpenBLAS |
| --- | --- | --- | --- |
| 592×8×56 (N,N) | 55.8 µs | 76.6 µs | 1.37 |
| 56×8×592 (C,N) | 51.9 µs | 92.7 µs | 1.79 |
| 256×56×56 (N,N) | 159.7 µs | 63.7 µs | **0.40** |
| 24×8×592 (C,N) | 22.4 µs | 44.0 µs | 1.96 |
| 16×8×592 (C,N) | 15.1 µs | 29.6 µs | 1.96 |
| **All 18, weighted by VASP's calls** | | | **1.54 warm, 1.34 cold** |

- **Accelerate's ZGEMM is slower on TiO2's shapes:** on 16 of 18 PBE shapes, and 1.3–1.5×
  overall. The HSE06 shapes give the same picture (1.49 warm, 1.29 cold). Every
  result matched the long-double reference exactly on both libraries.
- **It explains part of the PBE gap.** At about 3.4 s of ZGEMM per rank, 1.3–1.5×
  costs 1.2–1.8 s of the 3.7 s measured. The single-process replay cannot show
  the rest. A likely cause is eight ranks contending for the matrix units, which
  slows Accelerate's DGEMV in the 8-process replay (§7); it was not measured for
  ZGEMM.
- **One shape goes the other way.** 256×56×56 (N,N), a thicker product, is 2.5×
  faster on Accelerate. Thin band blocks (n = 8) favour OpenBLAS, thicker ones
  Accelerate. Routing ZGEMM by shape is a v0.7 lead (#21).

**Timing, HSE06 fixed work** (M1–M4, 15 Nov, D I I D; I = `v06a-accel`, plan cache
off):

| Pair | I | D | I / D | SCF steps, I / D |
| --- | --- | --- | --- | --- |
| M2 / M1 | 8,393.3 s | 8,064.4 s | 1.041× | 2,754, 2,752 / 2,635, 2,631 s |
| M3 / M4 | 8,117.8 s | 8,098.7 s | **1.002×** | 2,656, 2,648 / 2,641, 2,645 s |

- **M2 was disturbed.** Builds, relinks, tests and iCloud syncing of two new
  binaries ran on the host during M2. Its steps took 2,753 s, against 2,644–2,661 s
  for the same binary in K1 and K4 and in M3. The clean pair, M3/M4, is 1.002×.
- **Both pairs are `CPU A/B consistent`** (|dTOTEN|/N_atoms 1.8e-8 and 2.3e-8
  eV/atom, forces identical). Sampled D ranks show 182 and 166 BLAS frames in
  Accelerate and none in OpenBLAS.
- **As expected:** ZGEMM is 0.005% of an HSE06 rank's time (v0.4 census H1: 5.8
  rank-seconds in a 14,467 s run), and both routes run DGEMV/DGEMM on the same
  Accelerate routines.

**Decision (#9).** Direct is not more than 3% faster in both pairs, so by the rule
in §1 the two are **equivalent on HSE06**. On PBE direct is 9% slower. **The
interposer route stays the recommended one.**
- It routes each call to the faster library, keeping ZGEMM on OpenBLAS where that
  wins.
- It records per rank which library ran, which would have caught the silent
  OpenBLAS fallback above.
- It carries the plan cache (§4), which a direct link cannot.

`--direct-accelerate` stays as the baseline and as a documented fallback.

## 3. Converged HSE06, time to solution

TiO2 HSE06 single point run to convergence (EDIFF 1e-6, NELM 100), with the inputs
of v0.4 H1/H1b, restarted from the v0.4 PBE single point's WAVECAR. 8 ranks. One
pair, run back to back on 13–14 Nov: T1 on OpenBLAS (`v06a-off`), then T2 on the
Accelerate route (`v06a-accel`, DGEMV/DGEMM to Accelerate). The two binaries are
built from v0.5.0 and differ only in `DBLAS_ACCELERATE_DEFAULT`.

| | T1, OpenBLAS | T2, Accelerate route | Speedup |
| --- | --- | --- | --- |
| **Time to solution (LOOP+)** | **52,056 s (14.5 h)** | **34,433 s (9.6 h)** | **1.51×** |
| SCF steps to convergence | 12 | 12 | |
| Per SCF step (mean; range) | 3,806 s (3,801–3,825) | 2,636 s (2,634–2,640) | 1.44× |
| SCF loop, total | 45,668 s | 31,638 s | 1.44× |
| After SCF (exact-exchange forces) | 6,388 s | 2,796 s | 2.28× |
| Final TOTEN | −132.28535600 eV | −132.28535598 eV | |
| VBM / CBM / gap | 0.8696 / 4.4226 / 3.5530 eV | 0.8696 / 4.4226 / 3.5530 eV | |

- **Results agree.** `compare_runs.py` classes the pair `CPU A/B consistent`:
  - |dTOTEN|/N_atoms = 1.7e-9 eV/atom;
  - forces identical (max |dF| = 0);
  - both runs show 927,780 BLAS calls, complete evidence on all 8 ranks, and the
    library recorded per rank.

  The energies agree to about 1e-8 eV at every SCF step, so the two runs follow the
  same SCF path.
- **Why 1.51× and not v0.5's 1.76×.** v0.5's runs stopped after 2 SCF steps, so the
  forces, where Accelerate gains most (2.3×), were a larger share of the time. A
  converged run is 88% SCF steps on OpenBLAS, where the gain is 1.44×. The parts
  agree with v0.5: 1.46× per step and 2.31–2.32× on the forces there.
- **Against v0.4.** The same calculation on OpenBLAS took 13 SCF steps over two runs
  (H1, H1b), about 15.7 h. T1 converged in one run, in 12 steps.
- **Host.** Every SCF step lies within 0.7% of its run's mean, so neither run was
  disturbed. The 1-minute load of 8.9 recorded at T2's launch is T1's 8 ranks, which
  had just exited, still in the average.
- **Decision.** Both runs converge, the step counts are equal and the pair is
  `CPU A/B consistent`, so the rule in §1 applies: **Accelerate becomes the default
  for DGEMV/DGEMM** (`DBLAS_ACCELERATE_DEFAULT=1` from v0.6;
  `VMB_DBLAS_LIBRARY=openblas` restores OpenBLAS).
- **Limits.** One pair, not ABBA (four converged runs would take about 48 h). Run
  order is covered by the fixed-work pairs (v0.5, and K1–K4 here). Stress is not in
  the output of this case, so it was not compared.

### Why the forces gain 2.28× and the SCF steps 1.44×

**The force phase does the same FFTs as an exchange step, with 4–6 times the BLAS.**
Both phases loop over the same pairs of bands. For each pair they build the overlap
density, including its PAW augmentation (`rholm_kernel`, DGEMV), and transform it
forward and back (FFTW). What follows differs (VASP 6.6.1, CPU build, ISIF = 0):

| Per block of band pairs | SCF step (`FOCK_ACC`, `fock.F`) | Forces (`FOCK_FORCE`, `fock_frc.F`) |
| --- | --- | --- |
| Overlap density, `rholm_kernel` (DGEMV) | 1 | 1 |
| FFT forward and back | 1 | 1 |
| Projection onto the augmentation spheres, `rpromu_hf` (DGEMM) | 1 | 1 + 3 directions = **4** |
| D_LM transform, `calc_dllmm_trans` → `dllmm_kernel` (DGEMV) | 1 | 2 × 3 directions = **6** |

- **Where the extra calls come from.** The force needs the derivative of the
  augmentation charges with respect to each ion's position. VASP takes it by central
  finite differences:
  - for each of x, y, z it builds augmentation functions displaced by ±DIS
    (`RSPHER_ALL`, scaled by 1/(2·DIS));
  - it repeats the projection for each direction;
  - for each direction, `DLLMM_TRANS_ECCP_NL_FOCK` transforms both the undisplaced
    projections (`CDLM0`) and the displaced ones (`CDLM`), each through
    `calc_dllmm_trans`.

  With stress (ISIF ≥ 1) there are 9 directions, not 3.
- **The samples bear this out.** Taking `rholm_kernel` as the per-pair yardstick, it
  runs the same number of times in both phases. Data: v0.5's H1 OpenBLAS `sample`
  windows, 60 s on 2 of 8 ranks, main thread; parsed by `tools/sample_tree.py` in
  the workspace.

  | Ratio to `rholm_kernel` time | SCF step | Forces | Forces / SCF | Expected |
  | --- | --- | --- | --- | --- |
  | `dllmm_kernel` (DGEMV) | 1.49 | 8.9 | **6.0** | 6 |
  | `rpromu_hf` (DGEMM) | 0.34 | 1.15 | **3.4** | 4 |
  | FFTW | 3.6 | 3.4 | **0.94** | 1, if all the SCF step's FFTs are exchange |

- **So the force phase is BLAS-bound and the SCF step is not.** Shares of
  main-thread samples:

  | Phase | DGEMV + DGEMM | FFTW | MPI | VASP's own code |
  | --- | --- | --- | --- | --- |
  | SCF step | 32.9% | 38.4% | 13.9% | 13.4% |
  | Forces | 58.7% | 17.7% | 13.7% | 9.3% |

  `dllmm_kernel` alone is 46% of the force phase and 16% of an SCF step.
- **Amdahl bounds the observed speedups.** Accelerate's BLAS is 6.6–8.3× faster on
  these shapes (§4 of RESULTS-v0.5, weighted by VASP's time per shape). Two
  assumptions about MPI give the bounds:
  - MPI time fixed: SCF 1.39–1.41×, forces 1.99–2.07×;
  - MPI time shrinking with the BLAS time (the wait at collectives for the
    slowest rank's BLAS): SCF 1.66–1.70×, forces 2.59–2.75×.

  The observed 1.44× and 2.28× lie inside both bounds, in the lower half: most MPI
  time does not shrink.
- **Not settled here.** These shares come from the OpenBLAS run; the same phases were
  not sampled on the Accelerate route. Pinning down where each phase's speedup comes
  from (BLAS, MPI wait, cache effects) would need one sampled Accelerate-route
  fixed-work run (about 2.25 h). That is outside the v0.6 scope (see above), and
  noted for the write-up (#10).
- **Side observation, not pursued (it would mean changing VASP).** The undisplaced
  transform of `CDLM0` is recomputed for each direction from the same input, so 2
  of the 6 `calc_dllmm_trans` calls per pair repeat earlier work. The result does
  not depend on the direction: `CALC_DLLMM_TRANS` overwrites its output, and
  `ECCP_NL_FOCK` only reads it. Computing it once per band would need storage for
  one `CDIJ` per band in the block. It would remove about a third of
  `dllmm_kernel`'s time in the force phase, roughly 15% of that phase on OpenBLAS.

## 4. FFTW plan cache (#8)

**PBE single point, phase A** (binaries from v0.5.0, `8cfb4a4`, differing only in
`PLAN_CACHE_DEFAULT`; Accelerate route):

| Pair | Off | Cache | Ratio |
| --- | --- | --- | --- |
| C1 / C2 | 42.76 s | 41.40 s | 1.033× |
| C4 / C3 | 41.53 s | 42.81 s | 0.970× |
| C5 / C6 | 38.26 s | 35.65 s | 1.073× |

- **The cache works as designed.** 294,576 hits and 16 misses per run over 8 ranks,
  no bypasses; TOTEN, forces and stress bit-identical in every pair.
- **The timing is inconclusive.** The ratios disagree in sign. The host was busy
  (1-minute load 5–17, Spotlight indexing and other applications at 50–120% CPU).
  The ceiling here is the 3.7% planning share. A quiet rerun is in phase C (Q1–Q6).

**HSE06 fixed work, phase B** (K1–K4, 14–15 Nov, ABBA, Accelerate route, binaries
`v06a-accel` and `v06a-accel-cache`):

| Pair | Off | Cache | Ratio | SCF steps, off / cache |
| --- | --- | --- | --- | --- |
| K1 / K2 | 8,094.8 s | 7,263.8 s | **1.114×** | 2,644, 2,643 / 2,344, 2,340 s |
| K4 / K3 | 8,136.3 s | 7,202.4 s | **1.130×** | 2,657, 2,661 / 2,322, 2,321 s |

- **1.122× mean, 1.114–1.130×, in both orders.** Each SCF step is 11.3–12.6% shorter;
  the whole run (with the forces) is 10.3–11.5% shorter.
- **The cache is used as designed:** 159,736,908 hits, 32 misses and no bypasses
  per run, the same on every rank's report.
- **Results:** `CPU A/B consistent` (|dTOTEN|/N_atoms 8.3e-10 and 3.3e-9 eV/atom,
  forces identical). Unlike PBE they are not bit-identical, but neither are two HSE06
  runs of the same binary. The first SCF energies of identical v0.5 binaries already
  spread by 4.2e-7 eV; here K1 and K2 differ by 2.6e-7 eV at step 1 and 1.4e-8 eV
  at step 2.
- **Against the ceiling.** v0.5's timers put planning at 761–992 s per rank of an
  HSE06 fixed-work run. The ranks with the most work (913–992 s) set the pace, and
  against the 8,095–8,136 s here that is 11–12%. The measured 10.3–11.5% is most of it.

**PBE single point, quiet rerun, phase C** (Q1–Q6, 15 Nov): 1.055×, 1.040×,
1.044×, mean **1.046×**, spread 0.015. Results bit-identical; 294,576 hits and 16
misses per run. This settles the inconclusive phase A series. It is slightly above
the 3.7% planning share from the v0.5 timers. The likely reason, not measured, is
that the cache also saves destroying and reallocating each plan, which the planning
timer does not count.

**Decision.** At least 1% in both HSE06 pairs with results unchanged: **the cache
stays and is on by default from v0.6** (`PLAN_CACHE_DEFAULT=1`;
`VMB_FFTW_PLAN_CACHE=0` turns it off).

## 5. FFTW built with NEON

**Homebrew's FFTW has no SIMD on Apple Silicon.** Its formula passes SIMD flags only
on Intel, and its `libfftw3` holds none of FFTW's vector codelets. FFTW 3.3.11 was
built with `--enable-neon` (otherwise as Homebrew: clang, `--enable-threads
--enable-armv8-cntvct-el0`) into a private prefix: 332 vector codelets. The
source tarball matched Homebrew's pinned SHA-256.

**Standalone replay** (`bench/fftw_replay`, one thread, ABBA, busy-host
exploratory): each shape planned with `FFTW_ESTIMATE`, executed once and destroyed,
as VASP does, on the shapes and weights of the v0.5 profiles.

| Shapes (v0.5 profile) | Execute, Homebrew → NEON | Weighted speedup | Planning NEON / Homebrew | Max error against a direct DFT |
| --- | --- | --- | --- | --- |
| HSE06 (H1): 24×24×60 c2c, 99.9% of FFT time | 193 → 149 µs | **1.29×** | 1.05 | 7.5e-16 (both libraries) |
| PBE (A1): 26 shapes | — | **1.26×** | 1.29 | 8.7e-16 |

- The two libraries agree to ≤ 4.3e-16 on every shape, including the real-to-complex
  ones, which the direct DFT does not cover.
- **What it predicts end to end:** FFT execution is about 45% of an Accelerate-route
  HSE06 run and 35% of PBE, so about 1.11× and 1.07×.
- **First VASP pair (smoke test, 13 Nov):** PBE 33.8 s (NEON) against 38.9 s
  (Homebrew), `CPU A/B consistent`.

**End to end, phase D** (15–16 Nov; two binaries from one `libvmb.a` on the
Accelerate route with the plan cache off, differing only in the FFTW they link:
`v06n-accel-neon` and `v06n-accel-brew`). Every run's mapped `libfftw3` was checked
with `lsof` in a running rank.

| Case | Pair | Homebrew | NEON | Speedup |
| --- | --- | --- | --- | --- |
| PBE single point | F2 / F1 | 37.5 s | 32.6 s | 1.152× |
| | F3 / F4 | 37.4 s | 32.5 s | 1.151× |
| | F6 / F5 | 37.1 s | 32.6 s | 1.139× |
| HSE06 fixed work | G2 / G1 | 8,083.4 s | 7,169.0 s | **1.128×** |
| | G3 / G4 | 8,043.9 s | 7,407.3 s | **1.086×** |

- **PBE: 1.147× mean,** spread 0.013, results identical at printed precision (16
  SCF steps each).
- **HSE06: 1.107× mean,** both pairs `CPU A/B consistent` (|dTOTEN|/N_atoms 7.5e-9
  and 2.0e-8 eV/atom, forces identical). Per SCF step the gain is 1.09–1.14×
  (2,304–2,398 s against 2,623–2,640 s). G4 ran about 3.6% slower per step than
  G1, the other NEON run, which narrows the second pair; the host log shows no
  cause.
- **PBE beats the prediction (1.15× against 1.07×).** Saving 4.8 s per run needs
  VASP's transforms to run about 1.4× faster, not the replay's 1.26×. Possible
  causes are 8 ranks sharing memory bandwidth, where NEON's fewer instructions and
  passes count for more, or the replay's shape weighting. Neither was measured.
  The HSE06 result matches its prediction (1.11×).

**Decision.** At least 3% end to end in both orders, every pair `CPU A/B
consistent`: **the NEON build is the recommended FFTW from v0.6.** Build it as
above and relink with `scripts/relink-vasp.sh --fftw-prefix PREFIX`. The plan cache
keeps it (§6).

## 6. The release candidates (phase F, 16 Nov, added after the freeze)

Two binaries from one `libvmb.a`, built from the committed v0.6 code (`3016263`,
clean tree, both new defaults on: DGEMV/DGEMM on Accelerate, plan cache on),
relinked on Homebrew FFTW (`v06r-brew`) and on the NEON build (`v06r-neon`).

- **`make test` passes in full on the idle host:** ZGEMM 138 cases, Fortran ABI,
  `test_blas_fftw`, the Accelerate ABI test and the Python suites.
- **Smoke runs pass on both binaries,** each declaring Accelerate and the cache on
  every rank:
  - si2 on one rank;
  - PBE single point: 35.6 s on Homebrew FFTW, 30.7 s on NEON (1.161×), with
    294,576 cache hits and 16 misses.

**HSE06 fixed work, NEON against Homebrew with the cache on** (B N N B):

| Pair | Homebrew | NEON | Speedup | SCF steps, Homebrew / NEON |
| --- | --- | --- | --- | --- |
| R1 / R2 | 7,154.8 s | 6,379.6 s | **1.122×** | 2,304, 2,303 / 2,028, 2,035 s |
| R4 / R3 | 7,169.8 s | 6,486.7 s | **1.105×** | 2,309, 2,306 / 2,072, 2,070 s |

- **NEON keeps its gain with the cache on: 1.113× mean,** against 1.107× with the
  cache off (§5). The cache removes the planning, where NEON is slightly slower, and
  leaves execution, where it is faster. Both pairs are `CPU A/B consistent`
  (|dTOTEN|/N_atoms 1.7e-9 and 1.8e-8 eV/atom, forces identical). Each run had
  159,736,908 cache hits and 32 misses.
- **The Homebrew-FFTW release runs match K2/K3,** the cache runs built from v0.5.0
  (7,155–7,170 s against 7,202–7,264 s). The release code reproduces the decided
  configuration.

**The shipped setup against the starting point.** These figures compare across
sessions, same host and case. The OpenBLAS runs are v0.5's (12–13 Nov); the v0.6
runs are 15–16 Nov.

| Case | OpenBLAS (v0.5) | v0.6 setup (Accelerate, cache, NEON) | Speedup |
| --- | --- | --- | --- |
| HSE06 fixed work | 14,112–14,514 s (H7, H10, H2) | 6,380–6,487 s (R2, R3) | **about 2.2×** |
| PBE single point | 40.2 s (v0.5 phase H, OpenBLAS mean) | 30.7 s (R0d) | **about 1.3×** |

- **The factors multiply as expected.** From same-session pairs:
  - HSE06: 1.76 (Accelerate) × 1.12 (cache) × 1.11 (NEON) = 2.19;
  - PBE: 1.04 × 1.046 × 1.147 = 1.25.

  Both are close to the direct comparison. PBE comes out a little higher there,
  because the v0.6 Accelerate-route PBE runs were about 4% faster than v0.5's
  (37.2 s against 38.6 s).
- **Converged HSE06 (projection, not measured).** Release-candidate NEON runs take
  about 2,050 s per SCF step and about 2,320 s for the forces. On T1's 12 steps,
  that projects about 27,000 s against T1's 52,056 s: **about 1.9×**. One converged
  run of the final configuration would settle it. It is planned once v0.7 has
  frozen that configuration.

## 7. The 8-process BLAS replay (quiet rerun, carried over from v0.5)

`bench/blas_replay` on the H1 HSE06 DGEMV/DGEMM shapes, 8 replicas per step behind
a common start barrier, one thread each, ABBA per mode. Each step waited up to 30
min for a quiet host. Weighted by VASP's calls per shape (v0.5 H1 census):

| Mode | Steps (quiet / exploratory) | Accelerate speedup, median replica | Slowest replica |
| --- | --- | --- | --- |
| Warm | 3 / 1 | **5.98×** (quiet steps), 5.58× (all) | 3.80× (quiet), 3.73× (all) |
| Cold | 1 / 3 | 2.44× (all) | 1.64× (all) |

- **Contention costs Accelerate, but less than v0.5's exploratory series showed.**
  One process gets 8.3× (warm) and 6.6× (cold). Eight sharing the matrix units get
  about 6× warm and 2.4× cold for the median replica.
  - The slowest replica, which MPI ranks wait for, still gets 3.8× warm.
  - v0.5's busy-host series (cold only, 5 of 8 steps) gave 2.9× and 1.7×. The cold
    figures here agree with it.
- **Which mode applies to VASP was not measured.** The projector matrices VASP
  reuses (324×25 doubles, 65 KB) fit in cache, which favours the warm figures.
- Every replica's result matched the reference exactly.

## Limitations

- One system, one host, 8 ranks, NCORE 1, KPAR 1. The material series and the
  second host (M5 Pro Mac mini) are planned for v0.8 and v0.9 (#12).
- The end-to-end comparison against OpenBLAS (§6) is across sessions. Every
  decision rests on same-session ABBA pairs.
- The converged HSE06 figure for the full v0.6 setup is a projection (§6).
- In the direct-Accelerate baseline, Accelerate loads first, so ScaLAPACK's BLAS
  calls resolve to it too. A few LAPACK auxiliaries still came from OpenBLAS in the
  samples (`zlaset_`, `dlarnv_`, one sample each). A ScaLAPACK built on Accelerate
  was not tried.
- Two disturbed runs, M2 (§2) and G4 (§5), are reported as measured. Neither
  changes a decision.
- Run directories sit under the iCloud-synced Desktop (as in v0.5). Syncing new
  outputs and binaries is visible as load at some launches.

## Next (v0.7)

v0.7 closes the CPU-side exploration before the benchmarking in v0.8 and v0.9
(#23). It covers:
- FFTW measured plans through the plan cache, with a wisdom file, and a NEON FFTW
  built for this CPU (#20);
- the BLAS calls outside DGEMV/DGEMM: OpenBLAS's kernel family (it currently runs
  Neoverse-N1 kernels on this M3), BLIS, and ZGEMM routed by shape (#21);
- the DGEMV/DGEMM path itself (#22).

The GPU track is deferred (#13–#19).

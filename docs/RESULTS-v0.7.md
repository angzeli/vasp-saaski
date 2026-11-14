# v0.7 results: the GPU on top of the v0.6 CPU baseline

**Status: planned.** The decision rules below were written on 14 Nov 2026, while the
v0.6 runs were still going and before any timed v0.7 measurement. Sections marked
*pending* fill in as the runs finish. Tracking issue: #17; sub-issues #13 (larger
cells), #14 (per-call cost), #15 (GPU FFT), #16 (ZGEMM).

| Question | Answer so far |
| --- | --- |
| Does Accelerate as the zgemm_ CPU library agree with OpenBLAS, and is it faster? (#16) | *Pending (Z1–Z8)* |
| How much of a Co3O4-sized run falls in shapes the GPU could win? (#13) | *Pending (P3, P4, S1–S3)* |
| What is the per-call floor with 8 processes sharing the GPU? (#14) | *Pending (Gate L)* |
| Does the float-float GPU FFT beat NEON FFTW over 8 processes? (#15) | *Pending (Gate F)* |
| Can any ZGEMM kernel beat Accelerate on the thin band-block shapes? (#16) | *Pending (Gate Z)* |
| End to end, B\* against B\* + GPU `auto` | *Pending (T runs)* |

## 1. Entry condition and baseline

- v0.6 is tagged, its four headline decisions are made, and every v0.6 pair is
  `CPU A/B consistent`.
- **B\*** is the configuration v0.6 picks: DGEMV/DGEMM on Accelerate, NEON FFTW if it
  passes, the plan cache if its rule keeps it, through the interposer (the GPU paths
  hook in there).
- **B\*z** is B\* with the zgemm_ CPU path on Accelerate as well
  (`VMB_ZBLAS_LIBRARY=accelerate`), if rule 2.1 adopts it.
- Every GPU measurement is made on top of the baseline: the GPU takes only calls in its
  measured region, and every other call stays on the CPU routes.

## 2. Decision rules (fixed before measuring)

General, for every rule below:
- **Timing class.** Standalone gates count only runs classed `quiet` by
  `scripts/run_bench.py` or `scripts/run_replicas.py`. A busy-host run is
  exploratory and decides nothing.
- **Order.** Standalone comparisons run in A B B A order, as separate runs. VASP
  pairs are ABBA. Every condition must hold in both orders.
- **VASP runs.** One at a time, memory gate, no retries. `compare_runs.py` classes
  every pair, and CPU-only pairs must be `CPU A/B consistent`
  (|dTOTEN|/N_atoms ≤ 1e-5 eV/atom).

### 2.1 zgemm_ on Accelerate (Z1–Z8)

- Both pairs on both cases (TiO2 PBE single point, `co3o4-pbe-fw`) must be `CPU A/B
  consistent`, and every rank report must declare `zblas_library` accelerate with
  `libBLAS` resolved.
- If so, and B\*z is not slower than B\* by more than 1% in any pair, B\*z becomes
  the baseline for everything below. Otherwise B\* stays the baseline. The
  standalone ZGEMM gate then compares against OpenBLAS, and the reason is recorded.

### 2.2 Gate L: per-call floor (#14)

- **Measurement:** `build/gpu_latency` with 8 replicas
  (`scripts/run_replicas.py --concurrency 8`), all five wait methods. The one that
  counts is `event`, which is what `VMB_GPU_WAIT=spin` does. `block` is reported for
  comparison with v0.2/v0.4.
- **Rule:** a class of calls stays a GPU candidate only if the 8-replica median
  total of `event` is below 50% of its baseline CPU time per call. That CPU time is
  the call-weighted median over the shapes that carry 50% of the class's time in the
  P1–P4 profiles.
- **Choice of wait path:** `spin` is used in every later GPU run if its 8-replica
  median is lower than `block`'s in both orders. Otherwise `block` is used.

### 2.3 Gate F: GPU FFT (#15)

- **Measurement:** `build/fftw_replay --lib metal --convert gpu --wait W` (W from
  2.2) against `--lib` NEON FFTW. Both run with 8 replicas, A B B A, on the dft_3d
  shapes of P2–P4 (`bench/fft-shapes-v0.7.tsv`, its Co3O4 rows replaced by P3's
  observed shapes).
- **Throughput** of a run on a shape = the sum over replicas of 1 / (median
  execute time per call).
- **Pass**, per shape, needs both:
  - GPU throughput at least 2× NEON FFTW's;
  - `ref_relmax` at most 1e-13 on the GPU.
- **Region:** the FFT region is the set of shapes that pass. If no shape carrying at
  least 5% of a case's FFT time passes, the GPU FFT stops here.

### 2.4 Gate Z: ZGEMM (#16)

- **Z0, a bound before any new kernel.** For each shape in
  `bench/shapes-v0.7-co3o4.tsv` (refreshed from P3) carrying at least 5% of ZGEMM
  time, the GPU's best case is the Gate L `event` median plus the shape's bytes at
  250 GB/s. If the baseline's 8-replica time per call is below 1.5× that best case
  for every such shape, no kernel can pass Z1. The split-K kernel is then not
  written, and the GPU ZGEMM track stops.
- **Z1.** Otherwise the split-K kernel is written, and Gate Z1 is:
  `run_bench.py --concurrency 8 --cpu-lib accelerate` with the best wait path,
  where the GPU median is at least 1.5× faster per call than Accelerate. The run
  must have `err_tol` ≤ 1 and be bitwise deterministic.
- **Region:** the shapes that pass form the ZGEMM region.

### 2.5 Gate B and shipping

- **Gate B:** `vmb_shapes.py census` (and the profile, for FFT) must bound the rank
  time inside the passing regions at 5% or more in at least one case. If no case
  reaches it, the GPU track stops, and the result is the size trend.
- **Correctness first:** a C run with `force` and `VMB_CHECK=1` must show 0 shadow
  failures and be VASP-verified against its CPU run before any timed GPU run.
- **Ship:** `auto` with a region ships only if it is more than 3% faster than the
  baseline in both ABBA orders, with every pair VASP-verified. The default mode
  stays `off`. The converged pair T13–T14 must converge in the same number of SCF
  steps ± 1, with VASP-verified agreement.

### 2.6 Probes without a decision

- **S1–S2 (NSIM 8, 16):** census only. A larger NSIM changes the SCF path, so these
  runs make no accuracy claim and are not compared with the NSIM 4 run.
- **S3 (4 ranks):** census only.

## 3. VASP runs

8 ranks, NCORE 1, KPAR 1 unless stated. Times are estimates from v0.4–v0.6.

**New inputs** (kept private; none are committed):
- `co3o4-pbe-fw`: the v0.4 Co3O4 relaxed cell; IBRION −1, ISTART 0, NELM = NELMIN =
  12, ISPIN 2 with the v0.4 MAGMOM, LWAVE/LCHARG off.
- `tio2-221-pbe-fw`: the relaxed TiO2 cell as a 2×2×1 supercell (48 atoms), KPOINTS
  4×4×4, the TiO2 PBE INCAR otherwise, NELM = NELMIN = 12.

| IDs | Case | Binary / settings | Runs | Est. | Purpose | Condition |
| --- | --- | --- | --- | --- | --- | --- |
| A1 | TiO2 HSE06, converged | direct-Accelerate binary | 1 | ~7 h | v0.6 carry-over | direct linking won in v0.6 |
| Z1–Z4 | TiO2 PBE single point | B\* vs B\*z, ABBA | 4 | 3 min | rule 2.1 | always |
| Z5–Z8 | `co3o4-pbe-fw` | B\* vs B\*z, ABBA | 4 | ~1 h | rule 2.1 | always |
| P1 | TiO2 PBE single point | baseline, `VMB_PROFILE=1` | 1 | 1 min | shares on the baseline | always |
| P2 | TiO2 HSE06 fixed work | baseline, profile | 1 | ~2 h | the same for HSE06 | always |
| P3 | `co3o4-pbe-fw` | baseline, profile + census | 1 | ~15 min | inputs to Gates F and Z | always |
| P4 | `tio2-221-pbe-fw` | baseline, profile + census | 1 | ~15 min | size trend | always |
| S1–S2 | `co3o4-pbe-fw` | NSIM 8, 16, census | 2 | ~30 min | rule 2.6 | always |
| S3 | `co3o4-pbe-fw` | 4 ranks, census | 1 | ~25 min | rule 2.6 | always |
| O1–O2 | both new cases | original binary (OpenBLAS, Homebrew FFTW, backend off) | 2 | ~40 min | the overall figure against the starting point | always |
| C1–C2 | TiO2 PBE single point, `co3o4-pbe-fw` | GPU FFT `force` + `VMB_CHECK=1` | 2 | ~25 min | rule 2.5 | Gate F passed |
| C3 | `co3o4-pbe-fw` | ZGEMM `force` + `VMB_CHECK=1` | 1 | ~20 min | rule 2.5 | Gate Z passed |
| T1–T4 | `co3o4-pbe-fw` | baseline vs + GPU `auto`, ABBA | 4 | ~1 h | headline | C runs passed |
| T5–T8 | `tio2-221-pbe-fw` | same | 4 | ~1 h | size trend | C runs passed |
| T9–T12 | TiO2 PBE single point | same | 4 | 3 min | `auto` routes nothing and costs nothing | C runs passed |
| T13–T14 | Co3O4 PBE, converged single point | baseline vs `auto` | 2 | ~1.5 h | time to solution | T1–T4 shipped |
| T15–T18 | TiO2 HSE06 fixed work | same, ABBA | 4 | ~8 h | HSE06 FFTs | Gate L passes for 24×24×60 |

## 4. Tools (in the tree, not yet measured)

| Tool | What it does | Tested by |
| --- | --- | --- |
| `VMB_ZBLAS_LIBRARY=openblas\|accelerate` (build default `ZBLAS_ACCELERATE_DEFAULT`) | zgemm_'s CPU path, and the shadow-check reference, on the chosen library; declared per rank as `zblas_library` and checked against the resolved image | `test_zgemm` (run on both libraries), `tests/test_rank_reports.py` |
| `VMB_GPU_WAIT=block\|spin` (build default `GPU_WAIT_SPIN_DEFAULT`) | spin: unretained command buffer that signals a shared event, polled; declared per rank as `gpu_wait` | `test_zgemm` with spin, `tests/test_rank_reports.py` |
| `build/gpu_latency` | per-call round trip by wait method, split into queue, GPU and wake-up | Gate L |
| `bench/metal_fft.m`, `src/fft_df64.metal` | float-float 3D c2c FFT (mixed radix 4/2/3/5 Stockham), FP64 converted on the GPU or the CPU, exact power-of-two pre-scaling, envelope refusal | `build/test_metal_fft`: 2/3/5 shapes up to 512 per axis, both signs, both conversions and waits, against a direct DFT and FFTW (tolerance 1e-13; worst 9.2e-15), bitwise repeatability, refusals |
| `fftw_replay --lib metal` | the v0.6 replay protocol on the GPU FFT, with per-call phases | Gate F |
| `scripts/run_replicas.py` | N replicas of a benchmark with one start time, behind the memory gate | Gates L, F |
| `run_bench.py --cpu-lib`, `--gpu-wait` | the ZGEMM replay against Accelerate, with either wait path | Gate Z |
| `bench/shapes-v0.7-co3o4.tsv`, `bench/fft-shapes-v0.7.tsv` | observed shapes (Co3O4 ZGEMM from the v0.4 A5 census; TiO2 FFT from the v0.5 profiles); Co3O4 FFT grids pending P3 | — |

**Design note (exploratory, not a result).** A single 60-call smoke run of
`gpu_latency` on a busy host found that polling the command buffer's status left
about 78 µs of wake-up, against about 21 µs when polling a shared event. That run
is why `spin` polls an event. Gate L decides whether it helps.

**The GPU FFT kernel has not been tuned.** Each transform is three dispatches, one
per axis, and the strided axes read 32 neighbouring lines per threadgroup. Smoke
runs on the busy host were far slower than the memory-traffic estimate in #15.
Tuning comes before Gate F, and Gate F judges the tuned kernel.

## Limitations

- One host (M3 Max). The M5 Pro re-runs belong to #12.
- The GPU FFT covers complex 3D transforms only, with axes up to 512 points. The
  profiles put 99.7–100% of VASP's TiO2 FFT time there; Co3O4 is pending P3.
- Float-float keeps about 48 significand bits. FFT results agree with FFTW to about
  1e-14 relative; their effect on SCF convergence is tested only by the C and T13–T14
  runs.

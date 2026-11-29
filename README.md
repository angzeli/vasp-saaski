# vasp-saaski

Formerly `vasp-metal-backend`. The `VMB_*` settings, `libvmb.a` and the `vmb.*.v1`
report schemas keep their names.

> [!IMPORTANT]
> Independent, unofficial and experimental. This project is not affiliated with
> or endorsed by the VASP Software GmbH. It contains no VASP source code, VASP
> executables, proprietary patches or PAW/POTCAR datasets. Bring your own
> separately licensed VASP and potentials.

An opt-in Apple Metal backend for one numerical operation used by VASP 6.6.1
`vasp_std` on Apple Silicon: complex matrix multiplication through the public
reference-BLAS interface `ZGEMM`. The backend is attached at link time; the
licensed VASP objects are relinked privately and never leave the local machine.
Since v0.5 the same library also forwards VASP's DGEMV, DGEMM and FFTW calls, to
profile them and to offer two opt-in CPU-side routes.

## Status

**Current release: v0.8.0** (CPU only). On a series of materials (TiO2 at 12, 48 and 108
atoms, the 108-atom cell at the Γ point with and without an oxygen vacancy, and Co3O4),
**converged HSE06 runs reach their solution 1.23× to 2.58× faster** than the OpenBLAS
starting point (n = 3 each, the same SCF steps and results), for 1.20–1.94× less energy.
HSE06 fixed work is 1.22–2.82× faster and the PBE single point 1.02–1.39×, with every pair
`CPU A/B consistent`. The GPU route gives no VASP speedup. Summary:
[docs/RESULTS-v0.8.md](docs/RESULTS-v0.8.md) §3.

**Next: v0.9,** the same series on the M5 Pro Mac mini (#12).

| Release | Focus | Main result | Results |
| --- | --- | --- | --- |
| **v0.8.0** | The configuration on a series of materials, in seven stages (below) | Converged HSE06 **1.23–2.58×** vs OpenBLAS; fixed work 1.22–2.82×; PBE 1.02–1.39× | [v0.8](docs/RESULTS-v0.8.md) |
| v0.7.0 | ArmPL FFT; ZGEMM routed by shape | HSE06 fixed work ≈2.7× vs OpenBLAS; PBE 1.40× | [v0.7](docs/RESULTS-v0.7.md) |
| v0.6.0 | CPU routes on by default; NEON FFTW | HSE06 fixed work ≈2.2×; PBE ≈1.3× | [v0.6](docs/RESULTS-v0.6.md) |
| v0.5.0 | Call profiles; opt-in CPU routes | DGEMV/DGEMM on Accelerate: 1.76× on HSE06 fixed work | [v0.5](docs/RESULTS-v0.5.md) |
| v0.4.0 | TiO2 on the M3 Max | No ZGEMM call reaches the GPU-win region | [v0.4](docs/RESULTS-v0.4.md) |
| v0.3.0 | Managed 16-rank evidence | Per-rank reports; pinned binary manifests | [v0.3](docs/RESULTS-v0.3.md) |
| v0.2 | Safety fix (`afb272e`) | v0.1's silent wrong-result defect fixed | [v0.2](docs/RESULTS-v0.2.md) |
| v0.1 | Metal ZGEMM (`d3be811`) | Si2: GPU results consumed, same TOTEN; slower than the CPU | [v0.1](docs/RESULTS-v0.1.md) |

<details>
<summary>v0.8 by stage (v0.8a to v0.8g)</summary>

| Stage | Focus | Main result | Results |
| --- | --- | --- | --- |
| v0.8g | The converged headline runs; `s331`'s pair; the v0.8 summary | Converged HSE06 2.58× (12-atom TiO2) and 1.23× (O vacancy, `vasp_gam`); energy 1.94× and 1.20× less | [v0.8 §2.7, §3](docs/RESULTS-v0.8.md) |
| v0.8f | The GPU route on the 48- and 108-atom cells; the layout at NCORE 4; r2SCAN on three systems; the speedup broken down by stage | GPU 1.42× and 1.25× slower; r2SCAN 1.11–1.73×; Co3O4 HSE06 by stage: v0.6 1.75×, v0.7 1.18×, v0.8d 1.03× | [v0.8 §2.6](docs/RESULTS-v0.8.md) |
| v0.8e | The full series on the final configuration | HSE06 fixed work 1.22–2.82×, PBE 1.02–1.39× vs OpenBLAS, n = 3 each | [v0.8 §2.5](docs/RESULTS-v0.8.md) |
| v0.8d | A fast path for the tiny DGEMV calls of HSE06's exchange | HSE06 fixed work 1.03–1.05× vs v0.8c | [v0.8 §2.4](docs/RESULTS-v0.8.md) |
| v0.8c | FFT library chosen per transform kind and grid | `vasp_gam` HSE06 1.16–1.17× vs v0.8b; Co3O4 PBE 1.14–1.15× | [v0.8 §2.3](docs/RESULTS-v0.8.md) |
| v0.8b | `vasp_gam`'s real-to-complex FFT plans cached | `vasp_gam` HSE06 1.09× vs v0.8a, level with the OpenBLAS start | [v0.8 §2.2](docs/RESULTS-v0.8.md) |
| v0.8a | v0.7's configuration on four systems; DGEMV routed by stride and size | 12-atom TiO2 HSE06 2.70×, PBE 1.39× vs OpenBLAS; 108-atom PBE 0.76×, then 1.02× with the new route | [v0.8 §2.1](docs/RESULTS-v0.8.md) |

</details>

<details>
<summary>Full status by release</summary>

**v0.8 (`v0.8.0`; stages v0.8a to v0.8g, not tagged)**

- Standalone correctness: numerical gates unchanged; tests added for the DGEMV route, the FFT library selection, the tiny-DGEMV fast path (8,329 exact cases per mode, each bit for bit), the observables comparison, `vasp_gam` manifests, auto mode's GPU region and per-rank crash records
- Private relink: link-only relinks on the MacBook (M3 Max), now of `vasp_gam` as well as `vasp_std`
- VASP integration: 8 ranks, on 12-atom TiO2, the 108-atom cell at the Γ point with `vasp_std` and with `vasp_gam`, the same cell with an oxygen vacancy, and Co3O4: every A/B pair of v0.8a to v0.8g `CPU A/B consistent`, with gaps, band edges and moments in agreement; the GPU pairs of v0.8f `VASP-verified`: see [docs/RESULTS-v0.8.md](docs/RESULTS-v0.8.md)
- VASP performance acceleration: **CPU-side, by stage** (HSE06 is fixed work; "the OpenBLAS start" is the v0.5 starting point):
  - **v0.8a:** v0.7's configuration in triplicate: 12-atom TiO2 HSE06 2.70× and PBE 1.39× faster than the OpenBLAS start. On the 108-atom cell it was slower on PBE (0.76×), and on `vasp_gam` HSE06 (0.93×). DGEMV routed by stride and size, now the default, fixes the first: 1.02× faster than the start
  - **v0.8b:** the plan cache keeps `vasp_gam`'s real-to-complex plans: `vasp_gam` HSE06 1.085–1.091× as fast as v0.8a's configuration, which brings it level with the OpenBLAS start (1.003–1.014×)
  - **v0.8c:** the plan cache takes listed transforms from a second FFT library: `vasp_gam` HSE06 1.160–1.169× as fast as v0.8b's configuration and 1.168–1.176× as fast as the OpenBLAS start; `vasp_gam` PBE 1.057–1.059× and Co3O4 PBE 1.137–1.153× as fast as v0.8b's
  - **v0.8d:** a fast path for the tiny DGEMV calls of HSE06's exchange augmentation: 1.048–1.050× as fast as v0.8c's configuration on 12-atom TiO2, 1.044–1.051× on the 108-atom cell with `vasp_gam`, 1.026–1.031× on Co3O4; PBE level
  - **v0.8e:** every system on the final configuration against the OpenBLAS start, n = 3 each: HSE06 fixed work 2.82× (12-atom TiO2), 2.13× (48 atoms), 2.11× (Co3O4), 1.86× and 1.23× (108 atoms at Γ, `vasp_std` and `vasp_gam`), 1.22× (oxygen vacancy); PBE 1.39× (12 atoms), 1.27× (Co3O4) and 1.02–1.06× on the larger cells
  - **v0.8f:** the GPU route gains nothing at 48 and 108 atoms (1.42× and 1.25× slower with every ZGEMM on the GPU); at NCORE 4, 12-atom TiO2 PBE 1.48×; r2SCAN 1.11–1.73×; on Co3O4 HSE06, v0.6's changes give 1.75×, v0.7's 1.18× and v0.8d's 1.03×
  - **v0.8g:** converged HSE06, timed to solution, n = 3 per build: **2.58×** on 12-atom TiO2 at 8×8×4 and **1.23×** on the oxygen vacancy (`vasp_gam`), for 1.94× and 1.20× less energy; the 108-atom cell with k-points 2.01× on HSE06 fixed work and 1.025× on PBE
  - v0.8c's and v0.8d's additions are off by default in the library and on in the measured configuration. No GPU speedup

**v0.7 (`v0.7.0`)**

- Standalone correctness: numerical gates unchanged; ZGEMM route, ArmPL shim and FFT-library declaration tests added; full `make test` and `make test-armpl` pass on the release candidate
- Private relink: link-only relink on the MacBook (M3 Max), with ArmPL behind a `libfftw3` shim
- VASP integration: TiO2 at 8 ranks: every v0.7 pair `CPU A/B consistent`; stock VASP and the interposer with everything off within 0.5%: see [docs/RESULTS-v0.7.md](docs/RESULTS-v0.7.md)
- VASP performance acceleration: **CPU-side, on by default**: TiO2 HSE06 fixed work **about 2.7× faster** than OpenBLAS with ArmPL's FFT (1.24× over v0.6); PBE 1.40× in one session; converged HSE06 projected at about 2.4–2.5×. No GPU speedup

**v0.6 (`v0.6.0`)**

- Standalone correctness: numerical gates unchanged; Accelerate ABI, ZGEMM replay and no-backend comparison tests added; full `make test` passes on the release candidate
- Private relink: link-only relink on the MacBook (M3 Max), also linked directly against Accelerate and against a NEON FFTW
- VASP integration: TiO2 at 8 ranks: every v0.6 pair `CPU A/B consistent`, including a converged HSE06 run on each library (same energy, forces and band edges in 12 SCF steps): see [docs/RESULTS-v0.6.md](docs/RESULTS-v0.6.md)
- VASP performance acceleration: **CPU-side, on by default**: TiO2 HSE06 fixed work **about 2.2× faster** than OpenBLAS with the NEON FFTW (Accelerate DGEMV/DGEMM and the plan cache, both default, give about 1.97×); converged HSE06 1.51× on the Accelerate route alone; PBE about 1.3×. No GPU speedup

**v0.5 (`v0.5.0`)**

- Standalone correctness: numerical gates unchanged; forwarding, profiling, plan-cache, Accelerate-route and fixed-work comparison tests added
- Private relink: link-only relink on the MacBook (M3 Max)
- VASP integration: TiO2 at 8 ranks: DGEMV/DGEMM on Accelerate `CPU A/B consistent` with OpenBLAS on the HSE06 fixed-work case (|dTOTEN|/N_atoms 7.5e-9 eV/atom): see [docs/RESULTS-v0.5.md](docs/RESULTS-v0.5.md)
- VASP performance acceleration: **CPU-side only, opt-in**: DGEMV/DGEMM on Accelerate is 1.76× faster end to end on the TiO2 HSE06 fixed-work case (two pairs in opposite orders), 1.04× on the PBE single point. No GPU speedup

**v0.4 (`v0.4.0`)**

- Standalone correctness: numerical gates unchanged and passing; census, profile and relaxation-comparison tests added
- Private relink: link-only relink on the MacBook (M3 Max)
- VASP integration: TiO2 at 8 ranks, two series: PBE relaxation and single point with forced GPU results VASP-verified (4.9M and 1.0M calls, 0 shadow failures); HSE06 single point measured on the CPU only: see [docs/RESULTS-v0.4.md](docs/RESULTS-v0.4.md)
- VASP performance acceleration: **not established**: no TiO2 ZGEMM call reaches the GPU-win region; forcing ZGEMM onto the GPU is 2.6× slower end to end with PBE, and ZGEMM is 0.008% of rank time with HSE06

**v0.3 (`v0.3.0`)**

- Standalone correctness: numerical gates unchanged and passing; per-rank report and aggregation tests added
- Private relink: link-only relink on the Mac mini with the port's toolchain convention
- VASP integration: 16-rank managed qualification: see [docs/RESULTS-v0.3.md](docs/RESULTS-v0.3.md)
- VASP performance acceleration: **not established**

**v0.2 (final safety fix `afb272e`)**

- Standalone correctness: **passed** at `afb272e`: 138 C cases, 12 Fortran ABI calls, 15 run-comparison cases
- Private relink: verified (link only, `0344fdb` build)
- VASP integration: **verified on the earlier `0344fdb` build** (Si2: 802/802 consumed, 0 shadow failures, 0 range fallbacks, same TOTEN); **`afb272e` not VASP-tested**
- VASP performance acceleration: **not established**; synthetic benchmarks exploratory only (busy host)

**v0.1 (`d3be811`)**

- Standalone correctness: verified
- Private relink: verified
- VASP integration: **verified** on Si2: 802/802 GPU results consumed, same TOTEN
- VASP performance acceleration: not established

</details>

**Companion repositories.** Relinking and managed runs use the VASP port
[angzeli/vasp-6.6.1-macos-arm64-port](https://github.com/angzeli/vasp-6.6.1-macos-arm64-port)
(toolchain convention, managed runner, reviewed binary manifests). Managed jobs
and evidence binding use CMW,
[angzeli/computational-modelling-workflow](https://github.com/angzeli/computational-modelling-workflow).
Both expect separately licensed VASP and potentials supplied locally.

"VASP-verified" in these documents means only that `scripts/compare_runs.py`
accepted a backend-off and backend-on pair of the same case: the Si2 fixture, or in
v0.4 the TiO2 PBE relaxation and single point (correctness and dispatch). It is not
general validation.

v0.3 adds managed 16-rank execution evidence. Each MPI rank writes its own
versioned report, `scripts/vmb_evidence.py` aggregates them strictly, and the
VASP port's runner selects the relinked binary only through a reviewed, pinned
manifest. The contract is in [docs/CONTRACT-v0.3.md](docs/CONTRACT-v0.3.md),
and the changes are listed in [CHANGELOG.md](CHANGELOG.md).

v0.4 measures a realistic system, anatase TiO2 on an M3 Max, in two parallel series:
**PBE** (a variable-cell relaxation and a single point on the relaxed cell) and
**HSE06** (a hybrid single point on the same cell). It adds a shape census, a profile
attribution tool and a GPU-sharing benchmark. Results are in
[docs/RESULTS-v0.4.md](docs/RESULTS-v0.4.md).

v0.5 times DGEMV, DGEMM and FFTW call by call on every rank. It adds two opt-in
CPU-side routes: DGEMV/DGEMM on Accelerate (`VMB_DBLAS_LIBRARY`), and an FFTW plan
cache (`VMB_FFTW_PLAN_CACHE`, not yet measured on VASP). Results are in
[docs/RESULTS-v0.5.md](docs/RESULTS-v0.5.md).

v0.6 (CPU only) makes the CPU-side routes the default:
- DGEMV/DGEMM go to Accelerate: a converged TiO2 HSE06 run reaches its result 1.51×
  faster than on OpenBLAS;
- the FFTW plan cache is on: 1.12× on HSE06, 1.05× on PBE.

It also recommends a NEON build of FFTW: 1.11× on HSE06, 1.15× on PBE. Together,
TiO2 HSE06 fixed work runs about 2.2× faster than the OpenBLAS starting point, with
results that match. Linking VASP directly against Accelerate is equivalent on HSE06
and 9% slower on PBE, so the interposer route stays recommended. Decision rules and
results are in [docs/RESULTS-v0.6.md](docs/RESULTS-v0.6.md).

v0.7 (CPU only) closes the CPU-side exploration and freezes the configuration for
the benchmarks in v0.8 and v0.9:
- Arm Performance Libraries' FFT, loaded behind a `libfftw3` shim, replaces FFTW:
  1.24× on HSE06 fixed work and 1.11× on PBE against v0.6;
- ZGEMM calls with n ≥ 24, m ≥ 32 and k ≥ 56 go to Accelerate by default
  (`VMB_ZGEMM_ROUTE`): no slower on PBE.

TiO2 HSE06 fixed work now runs **about 2.7× faster** than the OpenBLAS starting
point, and the PBE single point 1.40× (measured in one session). Measured FFTW plans,
a NEON FFTW built for the M3, another DGEMV/DGEMM entry point and other BLAS
libraries were tested and not adopted. Decision rules, results and the frozen
configuration are in [docs/RESULTS-v0.7.md](docs/RESULTS-v0.7.md); see also
[VASP with Accelerate, a NEON FFTW or ArmPL](#vasp-with-accelerate-a-neon-fftw-or-armpl).

- **Correctness is not speedup.** The verified Si2 integrations show that GPU
  results can feed a converging SCF without changing the energy. At those sizes
  the GPU path is slower: VASP's elapsed time was 0.296 s with the backend off
  and 1.468 s on (v0.2 run, shadow check and telemetry enabled).
- **v0.1 defect fixed in v0.2.** v0.1 could silently consume wrong results for
  operands whose scales differ by about 2^90 or more within a matrix. The
  verified Si2 run did not contain such operands. v0.2 adds an
  exponent-range safety envelope with a counted fallback; see
  [docs/PRECISION.md](docs/PRECISION.md).
- **Overflow fix after the Si2 run.** PR #1 review found that the v0.2
  envelope did not bound the unscaled products and sums the CPU path forms.
  With a tiny alpha, a call whose FP64 evaluation overflows could reach the
  GPU. The fix (`afb272e`) rejects such calls as `range`. It passed the
  standalone regressions only; the Si2 result above is from the build before
  it (`0344fdb`). It is expected not to change Si2's routing, but no new VASP
  run has confirmed that.
- **Bound scope.** The overflow bound covers the intermediates of a
  conventional ZGEMM evaluation, not 3M/Gauss multiplication or other
  reassociations; see [docs/PRECISION.md](docs/PRECISION.md).
- **Exploratory benchmarks.** On a busy host, forced Metal beat single-thread
  OpenBLAS by 1.2 to 3.4× for synthetic shapes with m·n·k ≥ about 1.5e7. It was
  10 to 100× slower for Si2-sized shapes, because each call carries about
  0.25 ms of submit/sync latency. No auto rule is shipped from this data.
- **Real shapes are small.** Telemetry from the v0.2 Si2 run shows that every
  ZGEMM has m·n·k ≤ 1.5e5, at least 100× below the region where the GPU won.
  `auto` therefore keeps all of them on the CPU.
- **TiO2 confirms it (v0.4).** In both series no ZGEMM call reaches the GPU-win
  region (m·n ≥ 16384 and m·n·k ≥ 1.5e7).
  - With PBE, ZGEMM is 7.0–8.3% of rank time. Forcing it onto the GPU is 2.6× slower
    end to end, from about 0.56 ms per call with 8 ranks sharing the GPU.
  - With HSE06, ZGEMM is 0.008% of rank time.
  - FFTW is 38–41% of busy time in both series, and the HSE06 exchange DGEMV 29–32%.
- **The CPU libraries are the lever (v0.5).** Call timers on all ranks give:
  - HSE06 (fixed work): DGEMV 40%, DGEMM 7.5%, FFTW 31% (25% execution, 6.1%
    planning).
  - PBE: DGEMV 17%, FFTW 38% (35% execution, 3.5–3.7% planning).
  - Routing DGEMV/DGEMM to Accelerate makes the HSE06 case 1.76× faster end to end
    in both run orders, and the PBE single point 1.04×,
    with results within OpenBLAS's own run-to-run spread. It stays opt-in.
- Details: [docs/RESULTS-v0.1.md](docs/RESULTS-v0.1.md),
  [docs/RESULTS-v0.2.md](docs/RESULTS-v0.2.md),
  [docs/RESULTS-v0.4.md](docs/RESULTS-v0.4.md),
  [docs/RESULTS-v0.5.md](docs/RESULTS-v0.5.md). Default mode is off, and every
  default build still uses OpenBLAS and plain FFTW.

## How it works

- `libvmb.a` defines `zgemm_` (LP64 integers, gfortran hidden string lengths).
  Linked ahead of OpenBLAS, it receives every ZGEMM call made by VASP's own
  objects. Calls made inside ScaLAPACK or OpenBLAS stay inside those libraries.
- `VMB_MODE` selects `off` (default), `auto` or `force`.
  - `auto` uses the GPU only in shape regions with a reproducible measured win.
    None is established yet, so `auto` currently serves everything on the CPU.
  - `force` sends every eligible call to the GPU, for validation.
- An eligible call is packed into Metal shared buffers and computed by
  `src/zgemm_df64.metal` in float-float arithmetic (about 48-bit significands;
  Apple GPUs have no FP64). The kernel is compiled at runtime in IEEE-safe math
  mode.
- Before any GPU work, an exponent-range envelope must hold; otherwise the call
  is a counted `range` fallback. Any other declined call, and any GPU failure,
  goes to the original OpenBLAS `zgemm_`. That routine is resolved from the
  loaded OpenBLAS image itself: Metal pulls in Accelerate, so plain `RTLD_NEXT`
  would pick the wrong BLAS.
- C is written only after the whole GPU result has been validated, so there are
  no partial writes.
- Counters distinguish calls, GPU submissions, completed command buffers and
  results actually written into the caller's C (`consumed`).

## Build and test

Requires Apple Silicon, the Command Line Tools (clang, Metal framework), Homebrew
GCC 16.1 gfortran and OpenBLAS 0.3.34 at the paths in the `Makefile`.

```sh
make -j1 all                    # or: make -j1 PORT_ROOT=/path/to/vasp-port all
make -j1 test                   # numerical, Fortran ABI, per-rank report, census and profile tests
python3 -B tests/test_compare_runs.py
```

## Benchmark

```sh
python3 scripts/run_bench.py --output private/bench-NEW
```

The benchmark replays the synthetic shapes in `bench/shapes-v0.2.tsv`,
alternating direct single-thread OpenBLAS with forced Metal through the
Fortran-ABI entry point. Correctness is checked outside the timed regions, and
the run reports per-phase medians and quartiles.
- Caps: memory gate, one thread, a wall-time limit, and repetition and
  working-set limits.
- Timing on a busy host is labeled exploratory.
- `--concurrency N` (1–8) starts N replicas, each with one CPU thread, behind a
  start barrier, to model N ranks sharing one GPU.

`build/blas_replay replay|batch SHAPES.tsv --lib openblas|accelerate --output NEW.tsv` (DGEMV, DGEMM, and since v0.6 ZGEMM)
times observed DGEMV/DGEMM shapes with one thread, warm or with a cold matrix pool
(`--cold-mb`), against an exact reference.

`build/fftw_replay replay SHAPES.tsv --lib PATH/libfftw3.dylib --output NEW.tsv`
replays observed FFT shapes as VASP calls them (plan with `FFTW_ESTIMATE`, execute
once, destroy) on any libfftw3 loaded by path, timing planning and execution
separately. Complex results are checked against a direct DFT; `--dump` and
`fftw_replay compare A B` check agreement between two FFTW builds.

## Use with a private VASP build

```sh
scripts/relink-vasp.sh --port-root /path/to/vasp-port /path/to/vasp/build/std private/relink-NEW
VMB_MODE=force VMB_REPORT=vmb-report.txt mpirun -np 1 private/relink-NEW/vasp_std_vmb
```

For managed MPI runs, the VASP port's runner selects the relinked binary through
a reviewed manifest, written by `scripts/make-binary-manifest.py`, and sets the
per-rank variables itself (contract section C).

`scripts/run_si2.py --backend off|auto|force` stages a private Si2 case and
performs one bounded launch: 1 rank, one library thread, NCORE = KPAR = 1, 60 s
timeout, memory-pressure gate, ledger capped at two launches, own process
group, no retries.
- `--allow-warn-pressure` is an explicit override for WARN-level pressure only.
- `scripts/compare_runs.py OFF_DIR ON_DIR` classifies a pair as VASP-verified,
  CPU-only consistent or FAILED. It also compares ionic relaxations.
  - `--fixed-work` compares single points capped at exactly NELM electronic steps.
  - Two off-mode runs that agree are classed CPU A/B consistent (exit 4), as for an
    A/B of `VMB_DBLAS_LIBRARY`.
  - `--no-backend off|on` declares that one run has no backend (VASP linked
    directly against a BLAS): it must have no backend report and counts as off.
- `scripts/vmb_shapes.py census RUN_DIR --output OUT.json` merges a managed run's
  per-rank telemetry into one shape census. It reconciles the calls with the attempt
  evidence and bounds the share of rank time a region rule could save.
- `scripts/vmb_profile.py SAMPLE...` attributes the busy time in macOS `sample`
  reports of a rank to BLAS kernels, FFTW, MPI and VASP's own code.

| Variable | Default | Meaning |
| --- | --- | --- |
| `VMB_MODE` | `off` | `off`, `auto` (measured regions only; none yet) or `force` (validation) |
| `VMB_ENABLE` | off | v0.1 switch; `1` means `force` when `VMB_MODE` is unset |
| `VMB_CHECK` | off | `1` compares every GPU result with OpenBLAS before use (fails closed) |
| `VMB_REPORT` | none | file path (or `stderr`) for the exit report; single process only (refused when the world size is above 1) |
| `VMB_TELEMETRY` | none | file path for aggregated shape telemetry (no values or addresses); `rank` with `VMB_REPORT_DIR` |
| `VMB_REPORT_DIR` | none | v0.3 per-rank route: private directory receiving one claim and one report per rank |
| `VMB_ATTEMPT_ID` | none | required with `VMB_REPORT_DIR`; binds every report to one attempt |
| `VMB_EXPECT_WORLD_SIZE` | none | optional; must equal the launcher's world size |
| `VMB_PROFILE` | `0` | v0.5: `1` times DGEMV, DGEMM and FFTW per shape into `rank-RRRRR.profile.json`; `reuse` adds the DGEMV reuse probe. Needs `VMB_TELEMETRY=rank`. Build default `PROFILE_DEFAULT` |
| `VMB_DBLAS_LIBRARY` | `accelerate` | v0.5: `accelerate` sends `dgemv_` and `dgemm_` to Accelerate (results may differ in the last bits); the default since v0.6 (converged TiO2 HSE06 1.51× faster than OpenBLAS); `openblas` keeps them on OpenBLAS. Build default `DBLAS_ACCELERATE_DEFAULT` |
| `VMB_FFTW_PLAN_CACHE` | `1` | v0.5: `1` reuses repeated FFTW_ESTIMATE 3D plans; on by default since v0.6 (1.12× on TiO2 HSE06, 1.05× on PBE, results unchanged); `0` turns it off. Build default `PLAN_CACHE_DEFAULT` |
| `VMB_FFT_SELECT` | off | v0.8c: the path of a selection file (`scripts/make-fft-select.py`). The plan cache then takes the listed problems (plan kind and grid) from a second FFTW library's wisdom, e.g. a NEON build with PATIENT plans; everything else is unchanged. `off` or empty turns it off. Build default `FFT_SELECT_DEFAULT` |
| `VMB_DGEMV_TINY` | `off` | v0.8d: a fast path for DGEMV calls on matrices of at most 16,384 elements that would go to Accelerate (HSE06's exchange augmentation). `destride` runs strided calls through Accelerate's unit-stride path; `kernel-strided` and `kernel` use a NEON kernel, for strided calls only or for unit-stride ones too. Build default `DGEMV_TINY_DEFAULT` |
| `VMB_ZGEMM_ROUTE` | `shape` | v0.7: `shape` sends CPU ZGEMM calls with n ≥ 24, m ≥ 32 and k ≥ 56 to Accelerate and the rest to OpenBLAS (results may differ in the last bits; no slower on TiO2 PBE); `off` keeps every call on OpenBLAS. Build default `ZGEMM_ROUTE_DEFAULT` |
| `VMB_MIN_WORK` | 0 | minimum m·n·k sent to the GPU |
| `VMB_MAX_WORK` | 2^34 | maximum m·n·k sent to the GPU |
| `VMB_MAX_BYTES` | 2^30 | maximum packed buffer size |
| `VMB_TEST_NO_DEVICE`, `VMB_TEST_FAULT`, `VMB_TEST_AUTO_MIN_WORK` | off | test-only hooks |

### VASP with Accelerate, a NEON FFTW or ArmPL

Findings from v0.6 and v0.7 for anyone building VASP on Apple Silicon with
Homebrew's toolchain (Open MPI, ScaLAPACK, FFTW), independent of this backend:

- **Linking VASP directly against Accelerate needs two fixes.**
  - Accelerate's legacy `zdotc_` and `cdotc_` return their result the f2c way and
    crash when called from gfortran code. `scripts/accelerate-shim.c` replaces
    both; `make test` checks every value-returning BLAS/LAPACK function VASP
    imports (`tests/test_accelerate_abi.f90`).
  - Open MPI's `mpifort` links with `-flat_namespace`, and Homebrew's ScaLAPACK
    loads OpenBLAS. With `-framework Accelerate` in the usual place, VASP silently
    runs OpenBLAS. Pass `-Wl,-framework,Accelerate` ahead of the objects so
    Accelerate loads first, and check a running rank with `sample`.
  - `scripts/relink-vasp.sh --direct-accelerate OBJECT_DIR NEW_DIR` does both and
    records the load order.
  - **The interposer route is faster.** A direct link is equivalent to it on HSE06
    and 9% slower on PBE. It moves ZGEMM to Accelerate, which is 1.3–1.5× slower
    than OpenBLAS on TiO2's thin band blocks. It also cannot carry the plan cache.
- **Homebrew's FFTW has no SIMD on Apple Silicon.** Its formula enables SIMD only
  on Intel. FFTW 3.3.11 configured with `--enable-neon` (otherwise as Homebrew)
  makes TiO2 HSE06 1.11× faster end to end and the PBE single point 1.15× faster,
  with results unchanged. It keeps that gain with the plan cache on. It is the
  recommended FFTW from v0.6: build it into a private prefix and relink with
  `scripts/relink-vasp.sh --fftw-prefix PREFIX`.
- **Arm Performance Libraries' FFT is faster still (v0.7).** In VASP it is 1.24×
  faster than the NEON FFTW on HSE06 fixed work and 1.11× on PBE, with results
  `CPU A/B consistent`.
  - ArmPL (a separate download under Arm's licence) exports the FFTW interface,
    including the legacy Fortran `dfftw_*` symbols. It also exports BLAS and LAPACK,
    which must not bind in VASP.
  - `scripts/armpl-fftw-shim.c` (`make armpl-fftw ARMPL=PATH ARMPL_PREFIX=DIR`)
    builds a `libfftw3` that loads ArmPL privately (`RTLD_LOCAL`) and forwards only
    the FFTW entry points used. Relink with `scripts/relink-vasp.sh --fftw-prefix DIR`.
    `make test-armpl` checks that the results are bit-identical to ArmPL called
    directly and that no BLAS or LAPACK symbol binds to ArmPL.
  - ArmPL ignores FFTW's planner flags and wisdom.

## Standalone results (Apple M3 Max)

- `build/test_zgemm`: 138 cases.
- `build/test_fortran_abi`: 12 ZGEMM calls against a quad-precision oracle, plus
  DGEMV/DGEMM forwarding through the Fortran ABI (v0.5).
- `tests/test_rank_reports.py`: 16 cases (per-rank route, aggregation and v0.4
  timing fields).
- `build/test_blas_fftw`: DGEMV/DGEMM/FFTW forwarding, profiling, plan cache and
  Accelerate route (v0.5).
- `build/test_zgemm_route`: every routed ZGEMM call bit-identical to the library
  the rule names, with the route on and off (v0.7).
- `build/test_fftw_shim` (`make test-armpl`): transforms through the shim
  bit-identical to ArmPL, and no BLAS/LAPACK binding to ArmPL (v0.7).
- `tests/test_profile_route.py`: 21 cases (profile, cache, library, FFT-library
  and ZGEMM-route declarations).
- `tests/test_vmb_shapes.py`: 6 cases (census).
- `tests/test_vmb_profile.py`: 3 cases.
- `tests/test_compare_runs.py`: 31 cases (single-rank, multi-rank, relaxation,
  fixed-work and CPU A/B).

All pass. The tolerance per element, fixed before testing, is
`1e-18·max S + 8(k+2)·2^-48·S_ij`.

| Group | Worst err/tol | Worst max\|err\|/S |
| --- | --- | --- |
| 81-case sweep: all N/T/C pairs (mixed case), awkward sizes, padded ld, 4 alpha/beta pairs | 1.09e-1 | 9.3e-15 |
| Values spanning 1e±30, 1e-150, 1e+120 | 8.3e-3 | 1.0e-14 |
| Cancellation (result about 2^-30 of S) | 3.1e-4 | 5.9e-16 |
| Mixed scales up to 2^±200, beta·C imbalance 2^±300 (v0.2) | 1.6e-2 | — |
| Fortran ABI, quad-precision oracle | 2.7e-2 | — |

The following cases route to OpenBLAS exactly once and are bit-identical to
calling OpenBLAS directly:
- out-of-envelope operands: the diag(2^±90) regression, products near FP64
  underflow or overflow, unscaled products or partial sums that overflow under
  a tiny alpha, `inf - inf`, all-zero products;
- non-finite input, quick returns and invalid lda;
- a call below the size threshold, no device, or mode off or auto;
- injected faults: a GPU error, a non-finite GPU output, and a perturbed GPU
  output caught by the shadow check.

Repeated GPU calls are bitwise deterministic.

## Limitations

- One GPU operation (ZGEMM), with no measured VASP win. The CPU-side routes have been
  measured on one host (M3 Max) only, on TiO2 and Co3O4 (v0.8); v0.9 adds the M5 Pro.
- The per-rank route supports Open MPI launches. Under a bare `prterun`, which
  sets no world size, `VMB_EXPECT_WORLD_SIZE` gives it. Other launchers are not yet
  scoped. The literal `VMB_REPORT` and `VMB_TELEMETRY` paths remain single-process
  only. A rank that dies on a signal leaves a crash record with the ZGEMM call it was
  in (docs/CONTRACT-v0.3.md).
- **Accelerate's ZGEMM under memory pressure (#41).**
  - **The crash:** one 16-rank run of a 320-atom slab, at about 3.4 GB per rank on a
    64 GB Mac mini, died with SIGSEGV inside Accelerate's ZGEMM, on the shape route.
    The fault was a store into the buffer Accelerate allocates on each call, which
    libmalloc had handed back partly unmapped. It is attributed to libmalloc's reuse
    of freed large blocks under memory pressure, not to an operand or the route's
    shapes.
  - **Not reproduced:** stress tests sized like that run did not reproduce it in 2 h.
  - **The route stays on.** For a run that swaps heavily, `MallocLargeCache=0` in each
    rank's environment removes libmalloc's large-block cache. It cost about 19% of
    Accelerate's calls per second in the stress test. Alternatively,
    `VMB_ZGEMM_ROUTE=off` sends those calls to OpenBLAS.
- Float-float arithmetic is not IEEE FP64; see the tolerance policy. The range
  envelope is conservative.
- Timing so far is exploratory: busy host, single-thread CPU baseline,
  synthetic shapes.
- Paths are pinned to the validated Homebrew toolchain.

## License

The original work in this repository is released under the MIT License (see
`LICENSE`). It grants no rights to VASP software, source, executables or
PAW/POTCAR datasets.

## Author

[Angze Li (@angzeli)](https://github.com/angzeli)

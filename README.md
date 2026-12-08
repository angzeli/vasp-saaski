# vasp-saaski

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24648969.svg)](https://doi.org/10.5281/zenodo.24648969)

Formerly `vasp-metal-backend`. The `VMB_*` settings, `libvmb.a` and the `vmb.*.v1` report schemas keep their names.

> [!IMPORTANT]
> Independent, unofficial and experimental. This project is not affiliated with or endorsed by the VASP Software GmbH. It contains no VASP source code, VASP executables, proprietary patches or PAW/POTCAR datasets. Bring your own separately licensed VASP and potentials.

SAASKI (Source-Unmodified Acceleration on Apple Silicon via Kernel-Library Interposition) is a link-time interposer for VASP 6.6.1 on Apple Silicon. Linked ahead of OpenBLAS and FFTW, it receives VASP's ZGEMM, DGEMV, DGEMM and FFTW calls and sends each to the library a fixed rule names: Apple's Accelerate, Arm Performance Libraries' FFT, OpenBLAS or FFTW. VASP itself is unchanged: the licensed objects are relinked privately and never leave the local machine. An opt-in Apple Metal path for ZGEMM is included, but it gives no VASP speedup.

## Status

**Current release: v0.10.0** (CPU only). On a series of materials (TiO2 at 12, 48 and 108 atoms, the 108-atom cell at the Γ point with and without an oxygen vacancy, and Co3O4), **converged HSE06 runs reach their solution 1.23× to 2.58× faster** than the OpenBLAS starting point on a MacBook Pro (M3 Max), for 1.20–1.94× less energy, and **1.22× to 2.50× faster on a Mac mini (M5 Pro)**, for 1.24–2.34× less (n = 3 each, the same SCF steps and results). HSE06 fixed work is 1.22–2.82× faster on the M3 Max and 1.19–2.78× on the M5 Pro, and the PBE single point 1.02–1.39× and 1.05–1.56×, with every pair `CPU A/B consistent`. Every routing choice was made on the M3 Max: making them again on the M5 Pro gains nothing, so the built-in rules serve both. Summaries: [docs/RESULTS-v0.8.md](docs/RESULTS-v0.8.md) §3 and [docs/RESULTS-v0.9.md](docs/RESULTS-v0.9.md) §4.

v0.10 put two tests to that configuration on the M5 Pro ([docs/RESULTS-v0.10.md](docs/RESULTS-v0.10.md) §7):
- **Against the best fixed-library build,** VASP linked directly against Accelerate and a NEON FFTW with no SAASKI, **SAASKI's own gain on converged HSE06 is 1.46× on 12-atom TiO2 and 1.025× on the vacancy cell.** On HSE06 fixed work it is 1.01–1.42×, and 1.28× on 12-atom TiO2 against the fastest fixed build there.
- **The fixed build is faster on three PBE cases,** by up to 1.32×. Two of them are traced to the default DGEMV route on `vasp_gam`; the defaults are unchanged.
- **A converged HSE06 speedup on a held-out material, GaN, was predicted before its runs:** 1.759× predicted, 1.753× observed.

**Next: v0.11** (#45, #86): `vasp_ncl`, and three runs deferred from v0.10.

| Release | Focus | Main result | Results |
| --- | --- | --- | --- |
| **v0.10.0** | SAASKI against the best fixed-library build; a held-out prediction | Converged HSE06 **1.025–1.46×** over the fixed build; a GaN speedup predicted within 0.4% | [v0.10](docs/RESULTS-v0.10.md) |
| v0.9.0 | A second host, the M5 Pro Mac mini; per-machine calibration tested | Converged HSE06 1.22–2.50× vs OpenBLAS with the M3 Max's choices; the Mac mini's own choices gain nothing | [v0.9](docs/RESULTS-v0.9.md) |
| v0.8.0 | The configuration on a series of materials, in seven stages | Converged HSE06 1.23–2.58× vs OpenBLAS; fixed work 1.22–2.82×; PBE 1.02–1.39× | [v0.8](docs/RESULTS-v0.8.md) |
| v0.7.0 | ArmPL FFT; ZGEMM routed by shape | HSE06 fixed work ≈2.7× vs OpenBLAS; PBE 1.40× | [v0.7](docs/RESULTS-v0.7.md) |
| v0.6.0 | CPU routes on by default; NEON FFTW | HSE06 fixed work ≈2.2×; PBE ≈1.3× | [v0.6](docs/RESULTS-v0.6.md) |
| v0.5.0 | Call profiles; opt-in CPU routes | DGEMV/DGEMM on Accelerate: 1.76× on HSE06 fixed work | [v0.5](docs/RESULTS-v0.5.md) |
| v0.4.0 | TiO2 on the M3 Max | No ZGEMM call reaches the GPU-win region | [v0.4](docs/RESULTS-v0.4.md) |
| v0.3.0 | Managed 16-rank evidence | Per-rank reports; pinned binary manifests | [v0.3](docs/RESULTS-v0.3.md) |
| v0.2 | Safety fix (`afb272e`) | v0.1's silent wrong-result defect fixed | [v0.2](docs/RESULTS-v0.2.md) |
| v0.1 | Metal ZGEMM (`d3be811`) | Si2: GPU results consumed, same TOTEN; slower than the CPU | [v0.1](docs/RESULTS-v0.1.md) |

Each release's changes are in [CHANGELOG.md](CHANGELOG.md), and each results document has its plan, fixed before the runs, its runs and its decisions. "VASP-verified" in these documents means only that `scripts/compare_runs.py` accepted a backend-off and backend-on pair of the same case. It is not general validation.

**Companion repositories.** Relinking and managed runs use the VASP port [angzeli/vasp-6.6.1-macos-arm64-port](https://github.com/angzeli/vasp-6.6.1-macos-arm64-port) (toolchain convention, managed runner, reviewed binary manifests). Managed jobs and evidence binding use CMW, [angzeli/computational-modelling-workflow](https://github.com/angzeli/computational-modelling-workflow). Both expect separately licensed VASP and potentials supplied locally.

### The GPU route

- **Correct, but slower.** GPU results in float-float arithmetic feed a converging SCF without changing the energy (Si2 in v0.1 and v0.2, TiO2 in v0.4). But each call carries about 0.25 ms of submit and sync latency (0.56 ms with 8 ranks sharing the GPU), and VASP's ZGEMM calls are small: none on TiO2 reaches the region where the GPU won on synthetic shapes (m·n ≥ 16384 and m·n·k ≥ 1.5e7). Forcing ZGEMM onto the GPU is 2.6× slower end to end on 12-atom TiO2 PBE (v0.4), and 1.42× and 1.25× slower at 48 and 108 atoms (v0.8f).
- **The CPU libraries are the lever (v0.5 on).** DGEMV, DGEMM and FFTW take most of a hybrid run's time, and routing them gives the speedups above.
- **v0.1's defect, fixed in v0.2.** v0.1 could silently consume wrong results for operands whose scales differ by about 2^90 or more within a matrix. v0.2 adds an exponent-range envelope with a counted fallback, and `afb272e` also bounds the unscaled products under a tiny alpha; see [docs/PRECISION.md](docs/PRECISION.md).

## How it works

- **Interposition.** `libvmb.a` defines `zgemm_`, `dgemv_`, `dgemm_` and the FFTW entry points VASP uses (LP64 integers, gfortran hidden string lengths). Linked ahead of OpenBLAS and FFTW, it receives every such call made by VASP's own objects. Calls made inside ScaLAPACK or OpenBLAS stay inside those libraries.
- **The CPU routes, on by default.** DGEMM goes to Accelerate. DGEMV goes to Accelerate when it is strided or its matrix is at most 1 MiB, and to OpenBLAS otherwise. ZGEMM calls with n ≥ 24, m ≥ 32 and k ≥ 56 go to Accelerate and the rest to OpenBLAS. Repeated `FFTW_ESTIMATE` plans are cached, and ArmPL's FFT can be linked behind a `libfftw3` shim. Results may differ from OpenBLAS's in the last bits.
- **Two opt-in additions,** on in the measured configuration: an FFT library chosen per transform kind and grid (`VMB_FFT_SELECT`), and a fast path for tiny DGEMV calls (`VMB_DGEMV_TINY`).
- **A routing table (v0.9), off by default.** A `vmb.routing_table.v1` file (`VMB_ROUTING_TABLE`) replaces the four BLAS routing decisions above, and `scripts/vmb_calibrate.py` writes one from a host's own replays. The built-in rules, set on the M3 Max, did as well on the M5 Pro as a table made there (#38). v0.10 then found one DGEMV route that neither uses, `all`, 1.34× faster on two `vasp_gam` PBE cases on the M5 Pro ([docs/RESULTS-v0.10.md](docs/RESULTS-v0.10.md) §7.4); the defaults are unchanged.
- **The GPU path.** `VMB_MODE` selects `off` (default), `auto` or `force`. `auto` uses the GPU only inside a measured region, empty by default, so it serves every call on the CPU; `force` sends every eligible call to the GPU, for validation. An eligible call is computed by `src/zgemm_df64.metal` in float-float arithmetic (about 48-bit significands; Apple GPUs have no FP64), compiled at run time in IEEE-safe math mode. Outside the exponent-range envelope, a call is a counted `range` fallback. Any other declined call, and any GPU failure, goes to the original OpenBLAS `zgemm_`, resolved from the loaded OpenBLAS image itself: Metal pulls in Accelerate, so plain `RTLD_NEXT` would pick the wrong BLAS. C is written only after the whole GPU result has been validated.
- **Evidence.** Each rank's report declares its routes, libraries and call counts, and `scripts/vmb_evidence.py` checks them across ranks. The contract is [docs/CONTRACT-v0.3.md](docs/CONTRACT-v0.3.md).

## Build and test

Requires Apple Silicon, the Command Line Tools (clang, Metal framework), Homebrew GCC 16.1 gfortran and OpenBLAS 0.3.34 at the paths in the `Makefile`.

```sh
make -j1 all                    # or: make -j1 PORT_ROOT=/path/to/vasp-port all
make -j1 test                   # numerical, Fortran ABI, per-rank report, census and profile tests
python3 -B tests/test_compare_runs.py
```

`make test` passes on v0.10.0. `make test-armpl ARMPL=PATH ARMPL_PREFIX=DIR` checks the ArmPL shim.

## Use with a private VASP build

```sh
scripts/relink-vasp.sh --port-root /path/to/vasp-port /path/to/vasp/build/std private/relink-NEW
VMB_MODE=force VMB_REPORT=vmb-report.txt mpirun -np 1 private/relink-NEW/vasp_std_vmb
```

For managed MPI runs, the VASP port's runner selects the relinked binary through a reviewed manifest, written by `scripts/make-binary-manifest.py`, and sets the per-rank variables itself (contract section C).

**Tools:**
- `scripts/compare_runs.py OFF_DIR ON_DIR` classes a pair as VASP-verified, CPU A/B consistent or FAILED, and also compares ionic relaxations. `--fixed-work` compares single points capped at exactly NELM electronic steps, and `--no-backend off|on` declares a run linked directly against a BLAS.
- `scripts/compare_observables.py` compares the band edges, gaps and magnetic moments of two runs (`pair`), or the energy per atom across cells that fold exactly (`fold`).
- `scripts/run_si2.py --backend off|auto|force` stages a private Si2 case and makes one bounded launch (1 rank, 60 s timeout, memory-pressure gate, no retries).
- `scripts/vmb_shapes.py census RUN_DIR --output OUT.json` merges a managed run's per-rank telemetry into one shape census, and `scripts/vmb_profile.py SAMPLE...` attributes a rank's busy time in macOS `sample` reports to BLAS, FFTW, MPI and VASP's own code.
- `scripts/run_bench.py --output private/bench-NEW` replays synthetic ZGEMM shapes, single-thread OpenBLAS against forced Metal (`--concurrency N` for N replicas sharing the GPU). `build/blas_replay` and `build/fftw_replay` time observed BLAS and FFT shapes against an exact reference.

### Settings

| Variable | Default | Meaning |
| --- | --- | --- |
| `VMB_MODE` | `off` | `off`, `auto` (measured regions only; none by default) or `force` (validation) |
| `VMB_ENABLE` | off | v0.1 switch; `1` means `force` when `VMB_MODE` is unset |
| `VMB_CHECK` | off | `1` compares every GPU result with OpenBLAS before use (fails closed) |
| `VMB_REPORT` | none | file path (or `stderr`) for the exit report; single process only (refused when the world size is above 1) |
| `VMB_TELEMETRY` | none | file path for aggregated shape telemetry (no values or addresses); `rank` with `VMB_REPORT_DIR` |
| `VMB_REPORT_DIR` | none | v0.3 per-rank route: private directory receiving one claim and one report per rank |
| `VMB_ATTEMPT_ID` | none | required with `VMB_REPORT_DIR`; binds every report to one attempt |
| `VMB_EXPECT_WORLD_SIZE` | none | optional; must equal the launcher's world size, and gives it under a bare `prterun` |
| `VMB_PROFILE` | `0` | v0.5: `1` times DGEMV, DGEMM and FFTW per shape into `rank-RRRRR.profile.json`; `reuse` adds the DGEMV reuse probe. Needs `VMB_TELEMETRY=rank`. Build default `PROFILE_DEFAULT` |
| `VMB_DBLAS_LIBRARY` | `accelerate` | v0.5: `accelerate` sends `dgemv_` and `dgemm_` to Accelerate (the default since v0.6); `openblas` keeps them on OpenBLAS. Build default `DBLAS_ACCELERATE_DEFAULT` |
| `VMB_DGEMV_ROUTE` | `stride+small` | v0.8a: with Accelerate, strided DGEMV calls and unit-stride ones on matrices of at most `VMB_DGEMV_SMALL_BYTES` (1 MiB) go to Accelerate, the rest to OpenBLAS. `stride` sends only the strided ones, `all` every call (v0.7). Build default `DGEMV_ROUTE_DEFAULT` |
| `VMB_DGEMM_LIBRARY` | `accelerate` | v0.8a: `accelerate` or `openblas`. Build default `DGEMM_ACCELERATE_DEFAULT` |
| `VMB_FFTW_PLAN_CACHE` | `1` | v0.5: `1` reuses repeated FFTW_ESTIMATE plans, real-to-complex ones too since v0.8b; on by default since v0.6; `0` turns it off. Build default `PLAN_CACHE_DEFAULT` |
| `VMB_FFT_SELECT` | off | v0.8c: the path of a selection file (`scripts/make-fft-select.py`). The plan cache then takes the listed problems (plan kind and grid) from a second FFTW library's wisdom, e.g. a NEON build with PATIENT plans; everything else is unchanged. Build default `FFT_SELECT_DEFAULT` |
| `VMB_DGEMV_TINY` | `off` | v0.8d: a fast path for DGEMV calls on matrices of at most 16,384 elements that would go to Accelerate (HSE06's exchange augmentation). `destride` runs strided calls through Accelerate's unit-stride path; `kernel-strided` and `kernel` use a NEON kernel, for strided calls only or for unit-stride ones too. Build default `DGEMV_TINY_DEFAULT` |
| `VMB_ROUTING_TABLE` | none | v0.9: the path of a routing table (`vmb.routing_table.v1`, [docs/CONTRACT-v0.3.md](docs/CONTRACT-v0.3.md)) that sets the DGEMV, DGEMM and ZGEMM routes; `off` uses none. A missing or malformed table leaves the built-in rules, and the report says why. A `VMB_*` setting for one routine still wins for it. Build default `ROUTING_TABLE_DEFAULT` |
| `VMB_ZGEMM_ROUTE` | `shape` | v0.7: `shape` sends CPU ZGEMM calls with n ≥ 24, m ≥ 32 and k ≥ 56 to Accelerate and the rest to OpenBLAS; `off` keeps every call on OpenBLAS. Build default `ZGEMM_ROUTE_DEFAULT` |
| `VMB_AUTO_REGION` | none | v0.8f: `MN,MNK` gives `auto` a GPU region (m·n ≥ MN and m·n·k ≥ MNK), `none` empties it; for tests and standalone runs. Build defaults `AUTO_MIN_MN`, `AUTO_MIN_MNK` (empty) |
| `VMB_MIN_WORK` | 0 | minimum m·n·k sent to the GPU |
| `VMB_MAX_WORK` | 2^34 | maximum m·n·k sent to the GPU |
| `VMB_MAX_BYTES` | 2^30 | maximum packed buffer size |
| `VMB_TEST_NO_DEVICE`, `VMB_TEST_FAULT`, `VMB_TEST_AUTO_MIN_WORK` | off | test-only hooks |

### VASP with Accelerate, a NEON FFTW or ArmPL

Findings from v0.6 and v0.7 for anyone building VASP on Apple Silicon with Homebrew's toolchain (Open MPI, ScaLAPACK, FFTW), independent of this backend:

- **Linking VASP directly against Accelerate needs two fixes.**
  - Accelerate's legacy `zdotc_` and `cdotc_` return their result the f2c way and crash when called from gfortran code. `scripts/accelerate-shim.c` replaces both; `make test` checks every value-returning BLAS/LAPACK function VASP imports (`tests/test_accelerate_abi.f90`).
  - Open MPI's `mpifort` links with `-flat_namespace`, and Homebrew's ScaLAPACK loads OpenBLAS. With `-framework Accelerate` in the usual place, VASP silently runs OpenBLAS. Pass `-Wl,-framework,Accelerate` ahead of the objects so Accelerate loads first, and check a running rank with `sample`.
  - `scripts/relink-vasp.sh --direct-accelerate OBJECT_DIR NEW_DIR` does both and records the load order.
  - **The interposer route is faster.** A direct link is equivalent to it on HSE06 and 9% slower on PBE. It moves ZGEMM to Accelerate, which is 1.3–1.5× slower than OpenBLAS on TiO2's thin band blocks. It also cannot carry the plan cache.
  - **Measured again in v0.10, on the M5 Pro, against the full configuration:** a direct link against Accelerate and the NEON FFTW is 1.01–1.42× slower than the interposer on HSE06 fixed work and 1.025–1.46× slower on converged HSE06. It is faster on three PBE cases: by 1.32× on two `vasp_gam` cases, where the interposer's default sends large unit-stride DGEMV to OpenBLAS, and by 1.8% on one `vasp_std` case ([docs/RESULTS-v0.10.md](docs/RESULTS-v0.10.md) §7.2).
- **Homebrew's FFTW has no SIMD on Apple Silicon.** Its formula enables SIMD only on Intel. FFTW 3.3.11 configured with `--enable-neon` (otherwise as Homebrew) makes TiO2 HSE06 1.11× faster end to end and the PBE single point 1.15× faster, with results unchanged. Build it into a private prefix and relink with `scripts/relink-vasp.sh --fftw-prefix PREFIX`.
- **Arm Performance Libraries' FFT is faster still (v0.7).** In VASP it is 1.24× faster than the NEON FFTW on HSE06 fixed work and 1.11× on PBE, with results `CPU A/B consistent`.
  - ArmPL (a separate download under Arm's licence) exports the FFTW interface, including the legacy Fortran `dfftw_*` symbols. It also exports BLAS and LAPACK, which must not bind in VASP.
  - `scripts/armpl-fftw-shim.c` (`make armpl-fftw ARMPL=PATH ARMPL_PREFIX=DIR`) builds a `libfftw3` that loads ArmPL privately (`RTLD_LOCAL`) and forwards only the FFTW entry points used. Relink with `scripts/relink-vasp.sh --fftw-prefix DIR`. `make test-armpl` checks that the results are bit-identical to ArmPL called directly and that no BLAS or LAPACK symbol binds to ArmPL.
  - ArmPL ignores FFTW's planner flags and wisdom.

## GPU results (Apple M3 Max)

The tolerance per element, fixed before testing, is `1e-18·max S + 8(k+2)·2^-48·S_ij`.

| Group | Worst err/tol | Worst max\|err\|/S |
| --- | --- | --- |
| 81-case sweep: all N/T/C pairs (mixed case), awkward sizes, padded ld, 4 alpha/beta pairs | 1.09e-1 | 9.3e-15 |
| Values spanning 1e±30, 1e-150, 1e+120 | 8.3e-3 | 1.0e-14 |
| Cancellation (result about 2^-30 of S) | 3.1e-4 | 5.9e-16 |
| Mixed scales up to 2^±200, beta·C imbalance 2^±300 (v0.2) | 1.6e-2 | — |
| Fortran ABI, quad-precision oracle | 2.7e-2 | — |

Out-of-envelope operands, non-finite input, quick returns, invalid lda, calls below the size threshold, no device, mode off or auto, and injected faults (a GPU error, a non-finite GPU output, a perturbed output caught by the shadow check) all route to OpenBLAS exactly once, bit-identical to calling it directly. Repeated GPU calls are bitwise deterministic.

## Limitations

- One GPU operation (ZGEMM), with no measured VASP win. The CPU-side routes have been measured on two hosts, an M3 Max (v0.8) and an M5 Pro (v0.9), on TiO2 and Co3O4, and on GaN on the M5 Pro (v0.10).
- **The default DGEMV route on `vasp_gam` (v0.10).** On the M5 Pro, the route `all` (`VMB_DGEMV_ROUTE`) is 1.34× faster than the default on two 108-atom PBE cases, and 1.01× on their HSE06 fixed work. It was tested after the fact, on those cases only, and not on `vasp_std` or the M3 Max, where the default was set. The default is unchanged (#86).
- The per-rank route supports Open MPI launches. Under a bare `prterun`, which sets no world size, `VMB_EXPECT_WORLD_SIZE` gives it. Other launchers are not yet scoped. The literal `VMB_REPORT` and `VMB_TELEMETRY` paths remain single-process only. A rank that dies on a signal leaves a crash record with the ZGEMM call it was in (docs/CONTRACT-v0.3.md).
- **Accelerate's ZGEMM under memory pressure (#41).**
  - **The crash:** one 16-rank run of a 320-atom slab, at about 3.4 GB per rank on a 64 GB Mac mini, died with SIGSEGV inside Accelerate's ZGEMM, on the shape route. The fault was a store into the buffer Accelerate allocates on each call, which libmalloc had handed back partly unmapped. It is attributed to libmalloc's reuse of freed large blocks under memory pressure, not to an operand or the route's shapes.
  - **Not reproduced:** stress tests sized like that run did not reproduce it in 2 h.
  - **The route stays on.** For a run that swaps heavily, `MallocLargeCache=0` in each rank's environment removes libmalloc's large-block cache. It cost about 19% of Accelerate's calls per second in the stress test. Alternatively, `VMB_ZGEMM_ROUTE=off` sends those calls to OpenBLAS.
- Float-float arithmetic is not IEEE FP64; see the tolerance policy. The range envelope is conservative.
- Paths are pinned to the validated Homebrew toolchain.

## Citing

Releases from v0.8.1 on are archived on Zenodo. Cite the version you used: v0.8.1, which holds v0.8.0's code, results and data, is [10.5281/zenodo.24648970](https://doi.org/10.5281/zenodo.24648970), v0.8.2, which adds the power records, is [10.5281/zenodo.24649491](https://doi.org/10.5281/zenodo.24649491), and v0.9.0, which adds the M5 Pro, is [10.5281/zenodo.24793426](https://doi.org/10.5281/zenodo.24793426). [10.5281/zenodo.24648969](https://doi.org/10.5281/zenodo.24648969) always resolves to the latest version. The citation metadata is in [CITATION.cff](CITATION.cff) (GitHub's "Cite this repository").

## License

The original work in this repository is released under the MIT License (see `LICENSE`). It grants no rights to VASP software, source, executables or PAW/POTCAR datasets.

## Author

[Angze Li (@angzeli)](https://github.com/angzeli)

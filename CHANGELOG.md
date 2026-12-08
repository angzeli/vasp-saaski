# Changelog

## 0.10.0 (2026-12-08)

CPU-only, with no change to what the library does. v0.10 puts two tests to v0.9's configuration, T, on the Mac mini (M5 Pro). v0.10a asks how much of T's gain a fixed choice of libraries gives without SAASKI (#82). v0.10b asks whether the phase model (#81) predicts a converged speedup on a workload it hasn't seen (#83). The plans, fixed before the runs, the results and the summary (§7) are in [docs/RESULTS-v0.10.md](docs/RESULTS-v0.10.md). Both stages came in one PR (#90), and only v0.10.0 is tagged.

**The result.**
- **Against the best fixed-library build.** F is VASP linked directly against Accelerate and a NEON FFTW (`ac-neon`), chosen from six fixed builds by a rule fixed beforehand. On converged HSE06, T reaches its solution 1.46× faster than F on `b12` at 8×8×4 and 1.025× on `v331` (n = 3 each). So v0.9's 2.50× and 1.22× over the OpenBLAS start are 1.72× and 1.19× from F's libraries, and the rest from SAASKI. On HSE06 fixed work T is 1.01–1.42× faster than F over five systems, and 1.48× on `b12` on the M3 Max.
- **Where the fixed build is faster.** F is faster than T on three PBE cases: by 1.32× and 1.31× on the two `vasp_gam` cases, and by 1.8% on `g331s`. A follow-up test (a7) traced the `vasp_gam` cases to T's DGEMV route: with every DGEMV on Accelerate, T is 1.34× faster there and level with F. That route was tested after the fact, on those cases and that host only, and T's defaults are unchanged.
- **The fastest fixed build differs by case.** On `b12`, Accelerate with ArmPL's FFT (`ac-armpl`) is faster than F. A second follow-up test (a6) found T 1.28× faster than it on HSE06 fixed work and 1.22× on PBE.
- **The held-out prediction.** For 16-atom wurtzite GaN, a material outside the series, the model's converged HSE06 speedup was posted on #83 before any converged run on T: 1.7592×. The runs gave 1.7527× (−0.37%), against 1.6961× for the naive figure.
- **Agreement:** all 63 timed pairs that include a SAASKI build are `CPU A/B consistent`, and every observable agrees.

**Stage v0.10a (3–8 Dec 2026, #82).** The checks and the selection among six fixed builds (a0, a1), the series of ten cases (a2), the two converged cases (a3), the MacBook check on `b12` (a5), the report (a4), and the two follow-up tests (a6, a7). `scripts/relink-vasp.sh --direct-openblas` links VASP against OpenBLAS with no `libvmb.a`, for the fixed builds.

**Stage v0.10b (4–5 Dec 2026, #83).** The sizing step chose `gan16-k445`; then A's fixed work and converged runs, the prediction, and T's converged runs.

**Deferred to v0.11 (#86).** The DGEMV route on the M3 Max and on `vasp_std`, and `ac-armpl` against T on converged `b12`.

**Data.** `docs/data/outputs/v0.10` holds the `OUTCAR` and `OSZICAR` of all 174 runs, 167 on the Mac mini and 7 on the MacBook, and `docs/data` their extracts (`v0.10-runs.tsv`, `v0.10-summary.tsv`, `v0.10-observables.tsv`).

**Version.** The library declares 0.10.0. Its code is v0.9.0's; only the relink script gained an option. v0.10's measured builds are v0.9's T (libvmb at `2f0136d`), T_d from the same commit with one build default changed, and the fixed builds, which carry no libvmb.

## 0.9.0 (2026-12-03)

CPU-only. v0.9 repeats v0.8's measurements on a second, dedicated host, a Mac mini with an M5 Pro (#12), with every routing choice made on the M3 Max. It then tests whether making those choices again on the new host gains more (#38). The plans, fixed before the runs, the results and the summary (§4) are in [docs/RESULTS-v0.9.md](docs/RESULTS-v0.9.md). v0.9 ran in three stages, v0.9a to v0.9c, each with its own PR; only v0.9.0 is tagged.

**The result.**
- **v0.8's configuration carries over.** On the Mac mini, converged HSE06 runs reach their solution 2.50× (`b12` at 8×8×4) and 1.22× (`v331`) faster than the OpenBLAS start, against 2.58× and 1.23× on the M3 Max, for 2.34× and 1.24× less energy (n = 3 each, the same SCF steps and results).
- **The series.** HSE06 fixed work is 1.19–2.78× faster and the PBE single point 1.05–1.56×. PBE gains more than on the M3 Max, and HSE06 slightly less, in the forces of the cells of 48 atoms or more.
- **Per-machine calibration isn't needed.** U, with the Mac mini's own routing table, FFT selection, wisdom and fast-path mode, is level with v0.8's configuration on HSE06 (0.999–1.006) and 4–5% slower on two PBE cases. On the M3 Max, the calibration tool's own table was 3.6–10.1% slower than the VASP-validated rules: its replays keep every process in BLAS at once, which penalises Accelerate. The built-in rules stay the defaults on every host.
- **Agreement:** all 79 timed pairs are `CPU A/B consistent`, and each final energy matches the M3 Max's runs to within 2e-8 eV/atom.

**Stage v0.9a (23 Nov 2026, #68).** The Mac mini's toolchain, relinks from the same 321 objects with new manifests, the correctness tests and replays, and #41's guard run in full: 28,596 cases, none faulted. The guard is now `make test-zgemm-guard` (`tests/zgemm_guard/`).

**Stage v0.9b (23 Nov–2 Dec 2026, #71).** The series, the converged headliners and `s331`'s pair, A against T on the Mac mini, in six idle windows, with the Mac mini's power telemetry. Also predicting the Mac mini's HSE06 gain from the M3 Max: the host ratio of the other cases gets within 0.04× on average, post hoc.

**Stage v0.9c (2–3 Dec 2026, #12, #38, #81).**
- **The routing table (#38):** `src/vmb_routing.c` reads a `vmb.routing_table.v1` file from `VMB_ROUTING_TABLE`, or the build default `ROUTING_TABLE_DEFAULT`, and sets the DGEMV, DGEMM and ZGEMM routes from it. A missing or malformed table leaves the built-in rules, and the rank report declares which applied (`routing_table`, `docs/CONTRACT-v0.3.md`).
  - `scripts/vmb_calibrate.py` (`plan`, `run`, `decide`) writes a table from a host's own BLAS replays.
  - `scripts/relink-vasp.sh --routing-table` pins the table in the relink record.
  - Tests: `tests/test_routing_table.py`, `tests/test_vmb_calibrate.py`, `tests/routing_probe.c`.
- **Results:** step 2 (U with the M3 Max's choices against T, on the MacBook) failed its gate; step 4 (U against T on the Mac mini, 54 runs) found U level on HSE06; the process-count test, the FFT wisdom replay on both hosts, and the phase model (#81), post hoc, within 1.6% on both hosts. Step 6 (converged runs on U) was skipped by the user's decision.

**Data.** `docs/data/outputs/v0.9b` and `v0.9c` hold the `OUTCAR` and `OSZICAR` of all 170 runs, and `docs/data` their extracts (`v0.9b-*`, `v0.9c-*`): runs, observables, summaries, converged runs, energy, the replays without VASP, and the Mac mini's power log (`v0.9-power.tsv`, `v0.9-power-idle.tsv`).

**Version.** The library declares 0.9.0. v0.9's measured builds were relinked before this bump and declare 0.8.0: T is v0.8.0's code, and U is `0b4ddc7`.

## 0.8.2 (2026-11-29)

The power records behind v0.8's runs, archived. Data and documentation only: the code is v0.8.0's.

- **`docs/data/v0.8g-power.tsv`:** every reading of the Mac's battery controller, every 10 s, from 23 Nov 2026 18:53 to 29 Nov 01:57 UTC, which `v0.8g-energy.tsv` is made from.
- **`docs/data/v0.8g-powermetrics.tsv`:** every `powermetrics` sample of v0.8g's two profiled spans (CPU and GPU power, core activity, P-core frequency, thermal pressure), read out of the raw logs.
- **`docs/data/v0.8-power-events.tsv` and `v0.8-power-check.tsv`:** the sleep, wake and power-source events of macOS's power log, and every v0.8 run checked against them. No run overlaps a sleep; two v0.8g runs had short spans on battery; five 48-atom HSE06 runs aren't covered.
- **`docs/RESULTS-v0.8.md` §2.7** gains "The machine's power log", and `docs/data/README.md` lists the new files.

## 0.8.1 (2026-11-29)

An archival release, so that v0.8 has a citable DOI (Zenodo). Metadata only: the code, the results and the data are v0.8.0's, and the library still declares version 0.8.0.

- **`.zenodo.json`:** the archive's title, author, MIT licence, description and keywords.
- **`CITATION.cff`:** the same, for GitHub's "Cite this repository".
- **`README.md`, simplified:** what the project is, the status and results by release, how it works, building and use, the settings, and the limits. The per-release history, already in this file and the results documents, is left out. The settings table gains `VMB_DGEMV_ROUTE`, `VMB_DGEMM_LIBRARY` and `VMB_AUTO_REGION`, and a section on citing is added.
- **`docs/data/README.md`** lists v0.8e's to v0.8g's data files.
- **Every README is unwrapped,** one line per paragraph and list item. The unwrapping itself changes no word.

## 0.8.0 (2026-11-29)

CPU-only. v0.8 benchmarks v0.7's frozen configuration on a series of materials (#31): TiO2 at 12, 48 and 108 atoms, the 108-atom cell at the Γ point with and without an oxygen vacancy, and Co3O4. It fixes the losses the series showed (v0.8a to v0.8d) and measures the final configuration against the v0.5 OpenBLAS start: **converged HSE06 runs reach their solution 1.23× to 2.58× faster** (n = 3 each, in the same SCF steps to the same results), for 1.20–1.94× less energy. Across the series, HSE06 fixed work is 1.22–2.82× faster and PBE 1.02–1.39×. The GPU route still gives no gain. v0.8 ran in seven stages, v0.8a to v0.8g (v0.8f added 21 Nov 2026, #61; v0.8g added 22 Nov 2026, #65), each with its own PR; only v0.8.0 is tagged. The plan, fixed before any run, the results and the summary (§3) are in [docs/RESULTS-v0.8.md](docs/RESULTS-v0.8.md).

**Stage v0.8a (18 Nov 2026).**
- **v0.7's configuration, measured in triplicate, one session:** TiO2 HSE06 fixed work 2.70×, PBE 1.39× (12 atoms). On the 108-atom cell, HSE06 1.77× but PBE **0.76×**. On `vasp_gam`, HSE06 0.93×.
- **Both losses diagnosed:** the projector DGEMVs of large cells (#39), and the plan cache missing `vasp_gam`'s real-to-complex FFTs (#40, for v0.8b).
- **The new DGEMV route** fixes the first: the 108-atom PBE run is now 1.02× faster than the OpenBLAS start and 1.35× faster than v0.7, and the 12-atom results are unchanged.

**Stage v0.8b (19 Nov 2026).**
- **The plan cache now keeps `vasp_gam`'s real-to-complex plans (#40).** On the two Γ-point TiO2 HSE06 workloads (one M3 Max, eight ranks, three blocks each), `vasp_gam` runs:
  - 1.085–1.091× as fast as v0.8a's configuration;
  - 1.003–1.014× as fast as the v0.5 OpenBLAS start.

  That recovers v0.8a's gam regression. #40's estimate of 1.3–1.5× did not materialise. The two 12-atom `vasp_std` controls match v0.8a.
- **DGEMM stays on Accelerate.** On the 108-atom PBE blocks, OpenBLAS was 2.7–2.9% slower, which alone rules the switch out. The HSE06 blocks were mixed.
- **FFT replays:** at eight processes, rotating through 64 buffers took the replay's ratio from 1.48× to 1.08–1.11× (FFTW planned per call against ArmPL cached).
  - This is a plausible contributor to the small gain. VASP's own buffer use wasn't measured.
  - In the replay, a fixed buffer per plan didn't help.
- **The series' probes:** five of the six probe runs completed.
  - The 48-atom HSE06 fixed work takes about 3.8 h per run (projected from its probe).
  - The 108-atom 2×2×4 case is projected at 19–25 h per run.
  - The 1e-5 eV/atom fold check failed (4.8e-5 and 9.6e-5 eV/atom), almost all of it in VASP's Ewald term.

**Stage v0.8c (19 Nov 2026).**
- **The plan cache chooses the FFT library per plan kind and grid (#47).** On this machine it takes six listed problems from a NEON build of FFTW 3.3.11 with PATIENT plans, and everything else from ArmPL as before. One M3 Max, eight ranks, three blocks per case:
  - **`vasp_gam` HSE06** (the two Γ-point TiO2 workloads): 1.160–1.169× as fast as v0.8b's configuration, and 1.168–1.176× as fast as the v0.5 OpenBLAS start.
  - **`vasp_gam` PBE** (108 atoms): 1.057–1.059× as fast as v0.8b's.
  - **Co3O4 PBE** (`vasp_std`, 14 atoms): 1.137–1.153× as fast as v0.8b's. Its HSE06 fixed work is level (0.996–1.002): the exchange grid isn't among the listed problems.
  - **The two 12-atom TiO2 controls** are level with v0.8b's: none of their grids is listed.
- **Agreement:** all 45 comparisons are `CPU A/B consistent`, and gaps, band edges and moments are equal at the printed resolution.
- **Replays against VASP:** on the three gam cases, the measured gain is within 5% of the replay's figure (8 processes, 64 buffers in turn).
- **A 48-atom HSE06 probe** on the new configuration took 8,024 s against 9,260 s on v0.8a's: one run each, in different sessions, so not a gate.
- **Not measured in this stage:** the new configuration against the v0.5 start on PBE, on the 12-atom cell or on Co3O4.

**Stage v0.8d (20 Nov 2026).**
- **A fast path for the tiny DGEMV calls of HSE06's exchange augmentation (#48),** in its `kernel` mode, which a replay chose beforehand. One M3 Max, eight ranks, three pairs per case, against v0.8c's configuration:
  - **12-atom TiO2 HSE06** (`vasp_std`): 1.048–1.050× as fast.
  - **108-atom TiO2 HSE06 at Γ** (`vasp_gam`): 1.044–1.051× as fast.
  - **Co3O4 HSE06** (`vasp_std`): 1.026–1.031× as fast.
  - **PBE** (12-atom `vasp_std`, 108-atom `vasp_gam`): level (0.998–1.011). The path serves no call there.
- **Agreement:** all 30 gate comparisons are `CPU A/B consistent`, and gaps, band edges and moments are equal at the printed resolution.
- **VASP gained more than the replay implied:** 1.13–1.22× its warm figure on `vasp_std`, and 3.5× on `vasp_gam`. This isn't explained yet.
- **Stock `vasp_gam` equals the v0.5 start** within 0.5% on HSE06 and 0.1% on PBE, so the v0.5 start stays the baseline for `vasp_gam`.
- **ArmPL's plan flags don't matter:** MEASURE and PATIENT plans were 1–6% slower than ESTIMATE ones in a replay.
- **Against the v0.5 start,** across two steps of one session and not in one rotation: 108-atom `vasp_gam` HSE06 about 1.22×, PBE about 1.07×.
- **The session ran unattended:** a detached driver applied v0.8c's gates, ran the tests and replays, built the new configuration and started the chain.

**Stage v0.8e (20–22 Nov 2026).**
- **The series on the final configuration T (#27–#29, #44):** six systems, PBE single point and HSE06 fixed work, three runs per build in A B B A A B order, against the v0.5 OpenBLAS start. Every pair `CPU A/B consistent`.
  - **HSE06:** 12-atom TiO2 2.82×, 48-atom 2.13×, Co3O4 2.11×, the 108-atom cell at Γ 1.86× on `vasp_std` and 1.23× on `vasp_gam`, and with an oxygen vacancy 1.22×.
  - **PBE:** 12-atom TiO2 1.39× (from a rerun on a quiet host), Co3O4 1.27×, and 1.02–1.06× on the larger cells.
- **`s331`'s pair** (108 atoms with k-points) moved to v0.8g.

**Stage v0.8f (22–23 Nov 2026).**
- **The GPU route gains nothing at 48 and 108 atoms either:** every ZGEMM on the GPU made the PBE single point 1.42× and 1.25× slower, and only the calls in v0.4's region 1.07× slower. Every pair `VASP-verified`, and the shadow checks passed.
- **At NCORE 4** (8 ranks): 12-atom TiO2 PBE 1.48×; HSE06, one run each, 2.22× on 12-atom TiO2 and 1.14× on the 108-atom cell at Γ (`vasp_gam`).
- **r2SCAN:** 1.73× (12-atom TiO2), 1.40× (Co3O4), 1.11× (108 atoms at Γ, `vasp_gam`).
- **The speedup by stage** (Co3O4 HSE06): v0.6's Accelerate BLAS and plan cache 1.75×, v0.7's ArmPL FFT and ZGEMM route 1.18×, v0.8d's fast path 1.03×; 2.12× in all.

**Stage v0.8g (23–29 Nov 2026).**
- **Converged HSE06, timed to solution, n = 3 per build (#30):** 12-atom TiO2 at 8×8×4 **2.58×** (52,426 s to 20,284 s) and the oxygen vacancy on `vasp_gam` **1.23×** (4,115 s to 3,356 s), in the same SCF steps to the same results. One A run of the first is flagged (1.5% over the other two) and kept.
- **Energy to solution,** from the Mac's battery controller: 1.94× and 1.20× less (1.92× and 1.19× above idle).
- **The 108-atom cell with k-points:** HSE06 fixed work 2.01× (one pair), PBE 1.025×.
- **Why the gains differ:** on `vasp_std` the forces gain more than the SCF steps, and on PBE the large cells' projector DGEMVs stay on OpenBLAS, where no faster library was found. ScaLAPACK is 0.1% of the time at 504 bands.

### Added

- **A GPU region for auto mode (#61, stage v0.8f),** a build option (`AUTO_MIN_MN`, `AUTO_MIN_MNK`). Empty by default (both 0), so auto still serves every call on the CPU and no default changes. `VMB_AUTO_REGION` overrides it in tests and standalone runs. The rank report declares it (`auto_region`), and `scripts/vmb_evidence.py` checks it: well formed, the same on every rank, and no call sent towards the GPU without a region. Tested in `tests/test_zgemm.c` and `tests/test_rank_reports.py`.
- **A crash record per rank (#41).** A rank on the per-rank report route that dies on a signal (SIGSEGV, SIGBUS, SIGILL, SIGFPE, SIGTRAP, SIGABRT, SIGSYS or SIGTERM) writes `rank-RRRRR.crash.json`: the signal, the fault address, and the `zgemm_` call in progress or the last one made (its shape, beta and where it went). With `VMB_TELEMETRY=rank` it also writes the telemetry so far. The handler is async-signal-safe and then hands the signal on, so the runtime's handlers and the default action still follow. `scripts/vmb_evidence.py` validates each record's contents and lists crashed ranks, which still count as missing evidence. The README's limits describe #41's crash and its workaround.
- **Under a bare `prterun`,** which sets only `PMIX_RANK`, `VMB_EXPECT_WORLD_SIZE` gives the world size. A `VMB_REPORT_DIR` named `report` (any case) in the working directory is refused, as VASP writes `REPORT` there and APFS is case-insensitive.
- **`docs/data/outputs/` (#54):** the `OUTCAR` and `OSZICAR` of every run behind the results, v0.1 to v0.8g, copied byte for byte, each `LOOP+` checked against its extract.
- **`docs/data/`: v0.8c's to v0.8g's data,** as TSV files: the runs, pairs, observables, replays, censuses and profiles, and v0.8g's converged, fixed-work and energy extracts.
- **A fast path for tiny DGEMV calls (#48, stage v0.8d)**, off by default (`VMB_DGEMV_TINY=off|destride|kernel-strided|kernel`, build default `DGEMV_TINY_DEFAULT`).
  - **The calls:** HSE06's exchange augmentation calls DGEMV on 324×9 and 324×25 matrices, 331 million times per rank on 12-atom TiO2. `vasp_std` passes `incx = incy = 2`, and `vasp_gam` unit stride.
  - **What it serves:** a call bound for Accelerate whose matrix has at most 16,384 elements, with trans N or T, increments 1 or 2 and a non-zero alpha. Everything else keeps its route.
  - **`destride`** gathers a strided call into contiguous vectors, runs Accelerate's unit-stride DGEMV, and scatters the result back.
  - **`kernel-strided`** and **`kernel`** run a NEON kernel, for strided calls only or for unit-stride ones too. It sums in its own order, so results may differ from Accelerate's in the last bits.
  - **The rank report's `dblas_route`** declares the mode, the size bound and the calls served, and `scripts/vmb_evidence.py` checks them.
  - **Tests:** `tests/test_dgemv_tiny.c` runs 8,329 cases per mode with inputs whose sums are exact, so every result must match a reference loop bit for bit. It also checks that no element outside the BLAS contract is written.
- **FFT library selection in the plan cache (#47, stage v0.8c)**, off by default (`VMB_FFT_SELECT`, build default `FFT_SELECT_DEFAULT`).
  - **What it does:** a selection file names a second FFTW library, a wisdom file for it, and the cached problems it serves (plan kind and grid). On a cache miss for a listed problem, the kept plan comes from that library's wisdom (`FFTW_PATIENT | FFTW_WISDOM_ONLY`). So it's never measured at run time, and it's the same plan in every rank and run. Everything not listed is unchanged.
  - **Fallback:** a listed problem the wisdom lacks is planned by the linked library and counted.
  - **Checks:** the library is loaded privately. Both files are checked against the SHA-256 the selection file records, and a wrong file stops the program at start.
  - **`scripts/make-fft-select.py`** writes the selection file, and `scripts/relink-vasp.sh --fft-select` records it in `relink.txt`.
  - **The rank report's new `fft_select` section** declares the selection file's digest, the library, the problems listed, the fallbacks and the requests served per kind. `scripts/vmb_evidence.py` checks it against the plan cache's counts and across ranks.
  - **Tests:** `tests/test_fft_select.c` checks the results bit for bit against the selected library's own wisdom plans, with FFTW linked (`make test`) and with ArmPL linked and a NEON FFTW selected (`make test-armpl FFT_ALT=...`).
  - **Why:** in replays with 8 processes and 64 buffers in turn, a NEON build of FFTW 3.3.11 with PATIENT plans took 0.58–0.65× the FFT time of ArmPL on `vasp_gam`'s real-to-complex transforms. On `vasp_std`'s complex ones it won on two of eight grids (48×48×60 and 48×48×48). Homebrew's FFTW has no NEON codelets.
- **`scripts/compare_observables.py`:** band edges and gap per spin channel, and the total and site magnetic moments of two runs (`pair`), or the energy per atom across cells that fold exactly (`fold`), against thresholds fixed before the runs. Tested by `tests/test_compare_observables.py`, part of `make test-python`.
- **`scripts/make-binary-manifest.py --variant gam`** writes a manifest for a `vasp_gam` relink. The variant must match the object directory the relink used.
- **`bench/fftw_replay` memory options** (stage v0.8b):
  - `--arrays K` rotates the timed calls through K arrays;
  - `--cold` refills each array after its call instead of before, so with enough arrays the data comes from memory;
  - `--fixed` (with `--flags`) runs the plan on its own array, copying in and out.

  With the defaults, it runs as before.
- **`scripts/compare_observables.py fold --without-ewald`** (for the series, stage v0.8e): compares TOTEN − TEWEN per atom, VASP's total without its Ewald term, and prints each run's signed TEWEN difference per atom beside it. Without the flag, `fold` is unchanged. Tested in `tests/test_compare_observables.py`.
- **`docs/data/`: v0.8b's run and replay data, as TSV files.**
  - Every night08b run: case, manifest, block and position, `LOOP+`, elapsed time, host flags, and the `compare_runs.py` result.
  - The observables comparisons.
  - The FFT replay medians, with their invocations, weights and criteria.
- **`docs/data/`: the extracts of the manuscript's data request 01 (#10).**
  - Sampler extracts of v0.6's direct link (`v0.6-samples.tsv`) and of v0.8a's first night (`v0.8a-samples.tsv`).
  - Rank reports of v0.8b to v0.8e (`v0.8b-` to `v0.8e-rank-reports.tsv`; v0.8e as of 21 Nov 2026).
  - The censuses of the PBE runs A1 and A8 in `v0.5-census.tsv`.

  They were made on the former `paper-dev` branch, and until now only the manuscript's repository kept them.

### Changed

- **DGEMV is routed by stride and size (#39), the new default** (`DGEMV_ROUTE_DEFAULT=2`, `stride+small`; `VMB_DGEMV_ROUTE=stride` or `=all`, the latter restoring v0.7's every-DGEMV-to-Accelerate). With Accelerate selected:
  - DGEMV calls with `incx` or `incy` other than 1 go to Accelerate. These are the HSE06 augmentation DGEMVs, on which OpenBLAS is 10–14× slower.
  - Unit-stride DGEMV calls go to Accelerate when the matrix is at most `DGEMV_SMALL_BYTES` (1 MiB; `VMB_DGEMV_SMALL_BYTES`). That covers the projector tables of small cells, which stay in cache. Larger ones go to OpenBLAS.
  - The evidence for the split:
    - with stride alone, 12-atom TiO2 PBE ran 3.3–4.1% slower than `v07r`;
    - on the 108-atom cell, `v07r` was 1.32× slower than the OpenBLAS start, while the stride route made it 1.02× faster than the start and 1.35× faster than `v07r`.
  - The 1 MiB boundary is this host's; #38 calibrates it per machine.
  - The rank report's new `dblas_route` section declares the route, the threshold and the three kinds of call, and `scripts/vmb_evidence.py` checks it.
  - Results may differ in the last bits from v0.7's.
- **DGEMM's library is a build default** (`DGEMM_ACCELERATE_DEFAULT`, 1 = Accelerate, as before; `VMB_DGEMM_LIBRARY=accelerate|openblas`). v0.8 decides it by VASP pairs.
- **The FFTW plan cache also keeps `vasp_gam`'s real-to-complex plans (#40, stage v0.8b).** `dfftw_plan_dft_r2c_3d_` and `dfftw_plan_dft_c2r_3d_` with `FFTW_ESTIMATE` are cached the way `dfftw_plan_dft_3d_` has been since v0.6. These are the plans `vasp_gam` makes around every orbital and exact-exchange transform, which before went to ArmPL's planner each time.
  - **Replay** (8 processes, the 108-atom cell's grids): planning once is 1.15–1.37× faster per transform than planning every call.
  - **The rank report's `fftw_plan_cache`** now carries per-kind counts (`kinds`: `dft_3d`, `dft_r2c_3d`, `dft_c2r_3d`). `scripts/vmb_evidence.py` checks that they add up to the totals, and still accepts reports without them. It rejects `kinds` set to null as a malformed declaration; before, the aggregator raised a `TypeError` instead of returning a verdict.
  - **The batched and 1D plans** (`dfftw_plan_many_dft*_`, `dfftw_plan_dft_1d_`) still go to the planner. The 1D plans (the parallel charge FFTs) aren't on the hot path.
- **The project is renamed `vasp-saaski`** (formerly `vasp-metal-backend`). Rank reports now record `"name": "vasp-saaski"`. The evidence aggregator accepts both names, so earlier reports still verify. The `VMB_*` settings, `libvmb.a`, `include/vmb.h` and the `vmb.*.v1` schemas keep their names.
- **Binary manifests keep `"name": "vasp-metal-backend"`,** the backend name the port runner's v1 manifest contract requires (docs/CONTRACT-v0.3.md, section C). Written with `vasp-saaski`, as the rename first did, the runner refuses them (#35).

### Fixed

- **Rank reports declare version 0.8.0 (#72).** `VMB_VERSION` had stayed at 0.5.0, so the reports of v0.6 to v0.8 builds declared 0.5.0; their `source_commit` and `source_digest` identify the build. Binary manifests now take `backend.version` from `VMB_VERSION` too, instead of a fixed 0.3.0 that the port runner copied into every run's `RUN_METADATA.txt`; manifests already written keep 0.3.0. Stale header comments in `include/vmb.h`, `src/vmb_blas.c`, `src/vmb_fftw.c` and `scripts/relink-vasp.sh` now describe the current code, and the relink script's usage text prints in full.

## 0.7.0 (2026-11-17)

CPU-only. v0.7 closes the CPU-side exploration (#23) and freezes the configuration that v0.8 and v0.9 benchmark. Arm Performance Libraries' FFT, behind a `libfftw3` shim, and ZGEMM routed by shape make TiO2 HSE06 fixed work 1.24× faster than v0.6. That is **about 2.7×** faster than the OpenBLAS starting point (5,191–5,273 s against about 14,300 s), with matching results and VASP itself unchanged. The PBE single point is 1.40× faster than the start, measured in one session. Every decision follows a rule fixed before measuring. Results: [docs/RESULTS-v0.7.md](docs/RESULTS-v0.7.md).

### Changed

- **ZGEMM is routed by shape by default** (`ZGEMM_ROUTE_DEFAULT=1`; `VMB_ZGEMM_ROUTE=off` keeps every call on OpenBLAS).
  - CPU ZGEMM calls with n ≥ 24, m ≥ 32 and k ≥ 56 go to Accelerate, which was 1.16–3.5× faster on them in the replay with 8 processes. The rest stay on OpenBLAS, which is faster on the thin band blocks.
  - On the TiO2 PBE single point it is no slower in either order (0.999–1.007×, three pairs), `CPU A/B consistent`. This meets the rule fixed before the runs.
  - Results may differ from OpenBLAS in the last bits.
- **`make test` runs the GPU safety suite with the route off,** since its CPU reference is OpenBLAS. `test_zgemm_route` covers the route.

### Recommended

- **Arm Performance Libraries 26.07 FFT behind the new `libfftw3` shim,** in place of the NEON FFTW.
  - TiO2 HSE06 fixed work: 1.235–1.252× faster (three ABBA pairs).
  - PBE single point: 1.106–1.112× faster (three pairs).
  - Every pair is `CPU A/B consistent`.
  - In the replay with 8 processes it ran VASP's transforms 2.0–2.15× faster than the v0.6 setup.
  - ArmPL is a separate download under Arm's licence and is not redistributed. The NEON FFTW stays the fallback.

### Added

- **`scripts/armpl-fftw-shim.c`** (`make armpl-fftw ARMPL=PATH ARMPL_PREFIX=DIR`).
  - It is a `libfftw3` that loads ArmPL privately (`RTLD_LOCAL`) and forwards only the 13 FFTW entry points the interposer uses, so ArmPL's BLAS and LAPACK never bind.
  - `make test-armpl` checks that the transforms are bit-identical to ArmPL called directly and that no BLAS or LAPACK symbol binds to ArmPL.
  - `scripts/relink-vasp.sh` records ArmPL's path and digest and the shim's source digest in `relink.txt`.
- **Rank-report fields `fft_library` and `zgemm_route`.**
  - `fft_library` gives the FFTW image and its backend.
  - `zgemm_route` gives the rule and the number of routed calls.
  - `scripts/vmb_evidence.py` checks both on every rank.
- **`tests/test_zgemm_route.c`.** Every routed call is bit-identical to the library the rule names, with the route on and off.
- **`bench/fftw_replay`:**
  - `--flags estimate|measure|patient`;
  - `--wisdom-in` and `--wisdom-out`;
  - new-array execute on scratch plans, as the plan cache does;
  - `--start-at`, so several replicas start together.
- **`bench/blas_replay`:**
  - `--lib PATH`, to load any BLAS image such as BLIS;
  - `--entry fortran|cblas|newlapack`, to pick Accelerate's entry point;
  - `--dump`, for bitwise checks.
- **`build/blas_replay_vmb`.** The replay linked like VASP, to measure the interposer itself.

### Not adopted

- **FFTW measured plans (#20).** In the replay, PATIENT was 1.36–1.44× faster and MEASURE 1.20–1.30×, both passing the standalone gate, but ArmPL is faster still. PATIENT wisdom is the documented next step on the FFTW fallback.
- **A NEON FFTW built for the M3 (#20):** 1.00–1.01×, below the 5% gate.
- **Another Accelerate entry point for DGEMV/DGEMM (#22):** CBLAS and `$NEWLAPACK` ran 0.92–1.00×.
- **A trimmed interposer hot path (#22):** it fails the ≥2% gate, so v0.6's path stays.
- **Another library for the other BLAS calls (#21):** OpenBLAS `armv8` is at parity, BLIS ran 0.46–0.71× and Accelerate 0.52–0.83×.

### Measured

- **Stock VASP against the interposer with everything off:** within 0.5% on the PBE single point (three pairs), with identical results. The v0.5 OpenBLAS start is a fair baseline.
- **The converged HSE06 run is deferred to v0.8,** which runs it three times per condition in one session. v0.7 projects about 2.4–2.5× against the OpenBLAS start.

## 0.6.0 (2026-11-16)

CPU-only. The v0.5 routes become the defaults, and a NEON build of FFTW is recommended. TiO2 HSE06 fixed work now runs about 2.2× faster than the OpenBLAS starting point (6,380–6,487 s against about 14,300 s), with matching results, and VASP itself unchanged. Every decision follows a rule fixed before the timed runs. Results: [docs/RESULTS-v0.6.md](docs/RESULTS-v0.6.md).

### Changed

- **DGEMV and DGEMM go to Accelerate by default** (`DBLAS_ACCELERATE_DEFAULT=1`; `VMB_DBLAS_LIBRARY=openblas` keeps them on OpenBLAS). A converged TiO2 HSE06 single point reaches its result 1.51× faster than on OpenBLAS (14.5 h → 9.6 h), in the same 12 SCF steps and with the same energy, forces and band edges (`CPU A/B consistent`). This meets the decision rule fixed before the run. Results may differ from OpenBLAS in the last bits. All other BLAS calls stay on OpenBLAS.
- **The FFTW plan cache is on by default** (`PLAN_CACHE_DEFAULT=1`; `VMB_FFTW_PLAN_CACHE=0` turns it off). On TiO2 HSE06 fixed work it is 1.114× and 1.130× faster in the two ABBA pairs; on the PBE single point, 1.046× (three quiet pairs). Results are `CPU A/B consistent` in every pair (bit-identical on PBE). This meets the decision rule fixed before the runs (at least 1% in both HSE06 pairs).

### Recommended

- **FFTW 3.3.11 built with `--enable-neon`** in place of Homebrew's FFTW, which has no SIMD on Apple Silicon. Relink with `scripts/relink-vasp.sh --fftw-prefix`. It is 1.128× and 1.086× faster on TiO2 HSE06 fixed work (two ABBA pairs), and 1.147× on the PBE single point (three pairs), `CPU A/B consistent`. With the plan cache on it stays 1.105–1.122× faster.
- **The interposer route over VASP linked directly against Accelerate.** A direct link is equivalent on HSE06 (1.002× in the clean pair) and 9% slower on PBE.

### Added

- **`bench/blas_replay` replays ZGEMM shapes** (`op zgemm`, including conjugate transposes), with the same exact long-double check, to compare OpenBLAS and Accelerate on VASP's ZGEMM calls.

- **`scripts/relink-vasp.sh --direct-accelerate`.** It links VASP against Accelerate with no `libvmb.a` and no OpenBLAS on the link line, for the #9 baseline.
  - Accelerate is passed to the linker first (`-Wl,-framework,Accelerate`). Open MPI's `mpifort` links with `-flat_namespace` and Homebrew's ScaLAPACK loads OpenBLAS, so otherwise VASP silently runs OpenBLAS.
  - `relink.txt` records the variant, the namespace, the load order and the BLAS ScaLAPACK loads.
- **`scripts/accelerate-shim.c`.** gfortran-convention `zdotc_` and `cdotc_` over Accelerate's CBLAS: Accelerate's legacy versions use the f2c convention and crash when called from VASP.
- **`tests/test_accelerate_abi.f90`.** It calls every value-returning BLAS/LAPACK function VASP imports, as VASP declares them, against Accelerate with the shim. `make test` runs it.
- **`scripts/relink-vasp.sh --fftw-prefix`.** It links another FFTW install of the same version, such as a NEON build. Every `relink.txt` now records the FFTW path and digest.
- **`bench/fftw_replay`.** It replays observed FFT shapes as VASP calls them (plan with `FFTW_ESTIMATE`, execute once, destroy) on any libfftw3 loaded by path, timing planning and execution separately, with a direct-DFT accuracy check and cross-library comparison.
- **`compare_runs.py --no-backend off|on`.** It declares that one run carries no backend, as with VASP linked directly against a BLAS. That run must have no backend report, and counts as off mode for `CPU A/B consistent`.

### Results

- **Converged HSE06:** the Accelerate route reaches the converged result 1.51× faster than OpenBLAS (14.5 h → 9.6 h), in the same 12 SCF steps, with the same energy, forces and band edges. Per SCF step it is 1.44× faster, and on the exact-exchange forces 2.28×. The forces gain more because VASP's finite-difference force repeats the augmentation BLAS 4–6 times per band pair.
- **FFTW plan cache:** 1.12× on HSE06 fixed work and 1.05× on PBE, with 159,736,908 hits against 32 misses per HSE06 run.
- **Direct Accelerate (#9):**
  - every BLAS/LAPACK symbol VASP imports is in Accelerate except two ScaLAPACK helpers;
  - with the shim and Accelerate loaded first, the results match the interposer route;
  - on timing it is equivalent on HSE06 and 9% slower on PBE.

  A standalone replay finds Accelerate's ZGEMM 1.3–1.5× slower than OpenBLAS's on TiO2's thin band blocks (n = 8), but 2.5× faster on the thicker 256×56×56 shape.
- **NEON FFTW:** see Recommended. The PBE gain (1.15×) is larger than the standalone replay predicted (1.07×).
- **8-process BLAS replay (quiet):** Accelerate's DGEMV/DGEMM stay 6.0× faster warm (3.8× for the slowest replica) and 2.4× cold with 8 processes sharing the matrix units, against 8.3× and 6.6× for one process.
- **The full setup:** about 2.2× on HSE06 fixed work and about 1.3× on PBE, against v0.5's OpenBLAS runs. That comparison is across sessions; every decision rests on same-session ABBA pairs. The converged HSE06 figure for the full setup is a projection (about 1.9×).

## 0.5.0 (2026-11-13)

v0.4 showed that ZGEMM is not where TiO2's time goes. This release times DGEMV, DGEMM and FFTW instead, and adds two opt-in CPU-side routes. The numerical policy, the ZGEMM modes and the evidence contract are unchanged, `auto` still has no regions, and every default build behaves as 0.4. Results: [docs/RESULTS-v0.5.md](docs/RESULTS-v0.5.md).

### Added

- **DGEMV, DGEMM and FFTW profiling behind the interposer.**
  - `dgemv_`, `dgemm_` and the `dfftw_*` entry points VASP imports are forwarded unchanged to OpenBLAS and libfftw3, bit-identical and tested.
  - With `VMB_PROFILE=1` (or a `PROFILE_DEFAULT=1` build) and `VMB_TELEMETRY=rank`, they record calls, time and call site per shape, and FFTW plans against executes, into a per-rank `rank-RRRRR.profile.json` (`vmb.rank-profile.v1`).
  - `VMB_PROFILE=reuse` (`PROFILE_DEFAULT=2`) also probes DGEMV matrix reuse.
  - The evidence aggregator binds each profile to its rank report.
- **`VMB_DBLAS_LIBRARY=openblas|accelerate`** (build default `DBLAS_ACCELERATE_DEFAULT`). It forwards `dgemv_` and `dgemm_` to Accelerate's libBLAS instead of OpenBLAS, and leaves every other routine unchanged.
  - Every rank report declares the library and image it resolved, and the aggregator requires the ranks to agree.
  - Default: OpenBLAS.
- **`VMB_FFTW_PLAN_CACHE=0|1`** (build default `PLAN_CACHE_DEFAULT`). It keeps one FFTW plan per repeated `FFTW_ESTIMATE` 3D problem and hands VASP a handle onto it.
  - Rank reports declare the cache and its hit, miss and bypass counts.
  - Tests compare cached results bit for bit with FFTW's own plans.
  - Default: off. **Not measured on VASP** ([#8](https://github.com/angzeli/vasp-metal-backend/issues/8)).
- **`bench/blas_replay`.** It times observed DGEMV/DGEMM shapes on OpenBLAS or Accelerate, warm or cold, against an exact reference.
- **`compare_runs.py`:**
  - `--fixed-work` compares single points capped at exactly NELM electronic steps.
  - A new `CPU A/B consistent` class (exit 4) covers pairs where both runs are in off mode, as in an A/B of a CPU-side setting.
- **GPU wait split.** It is reported as queue, execution and wake-up time, from Metal's GPU timestamps; `shape_replay` records both new phases.
- **`vmb_shapes.py`** gains a profile census, and **`vmb_profile.py --callers`** attributes sampled library time to the calling VASP routines.

### Fixed

- The evidence aggregator now reads profile files whole. They used to stop at the 64 KiB report limit, so every real VASP profile was judged malformed.
- Caller attribution now skips the backend's own interposer frames.
- The rank report object is rebuilt whenever its embedded identity changes.

### Findings

Anatase TiO2 at 8 ranks on the same MacBook Pro M3 Max as 0.4.
- **Where the time goes (call timers, all ranks):**
  - HSE06 (fixed at 2 electronic steps): DGEMV 40%, DGEMM 7.5%, FFTW execution 25%, FFTW planning 6.1%.
  - PBE: DGEMV 17%, FFTW execution 35%, FFTW planning 3.7%.
  - FFTW plans every transform again: one plan per execute in both series.
- **DGEMV/DGEMM on Accelerate (HSE06, fixed work):**
  - Speed: **1.76× faster end to end** in two pairs run in opposite orders (14,115 s against 8,024 s, and 14,517 s against 8,243 s); 1.46× per SCF step and 2.31× on the exact-exchange forces.
  - Correctness: `CPU A/B consistent` in both pairs, with |dTOTEN|/N_atoms ≤ 7.5e-9 eV/atom and identical forces and band edges at printed precision.
  - The standalone replay, weighted by VASP's shape mix, predicts 1.70–1.75×.
- **DGEMV/DGEMM on Accelerate (PBE single point):** 1.04× faster in three ABBA pairs (40.2 s against 38.6 s), with identical TOTEN and forces. PBE's tall DGEMV gains little.

## 0.4.0 (tagged retroactively at the PR #6 merge, `80b438c`)

A measurement release: whether realistic VASP workloads produce ZGEMM calls the GPU can win. Numerical policy, modes and the evidence contract are unchanged; `auto` still has no regions. Results: [docs/RESULTS-v0.4.md](docs/RESULTS-v0.4.md).

### Added

- **Per-rank timing.** Rank reports gain optional `timing` (seconds in GPU attempts and in OpenBLAS) and `work_decades` (calls per m·n·k decade). The aggregator validates and sums them, and still accepts v0.3 reports. The compact summary is unchanged.
- **`scripts/vmb_shapes.py`.** A shape census of a managed run from per-rank telemetry. It reconciles the calls with the attempt evidence, bins work by decade, bounds the share of rank time any region rule could save, and exports observed shapes for replay.
- **`scripts/vmb_profile.py`.** Attributes the busy time of a rank sampled by macOS `sample` to BLAS kernels, FFTW, MPI and VASP's own code.
- **`run_bench.py --concurrency N`.** N `shape_replay` replicas, each with one CPU thread, start together behind a barrier (`shape_replay --start-at`), modelling N ranks sharing one GPU.
- **Ionic relaxations in `compare_runs.py`.** Electronic convergence per ionic step, the required-accuracy stop, step counts, and final energy, forces, stress and lattice, against thresholds fixed before any run.

### Findings

Anatase TiO2 on an idle MacBook Pro M3 Max, in two parallel series. Gate A failed in both, so `auto` stays empty.
- **PBE** (a variable-cell relaxation at 4–8 ranks, and a single point on the relaxed cell):
  - **Census:** ZGEMM is 7.0–8.3% of rank time, and no call reaches the GPU-win region.
  - **Correctness:** with every ZGEMM forced onto the GPU and the shadow check on, the relaxation (4.9 million calls) and the single point (1.0 million) both match their CPU runs, with 0 failures (VASP-verified).
  - **Timing:** forcing ZGEMM onto the GPU without the check is 2.60× slower end to end on the relaxation (557 ± 7 s against 214 ± 2 s) and 2.54× on the single point. That comes from about 0.56 ms of per-call GPU latency.
  - **Profile:** FFTW is the largest library-reachable work (38–41% of busy time).
- **HSE06** (a hybrid single point on the same cell, CPU only, converged in 13.5 h):
  - **Census:** ZGEMM falls to 0.008% of rank time, with 0 calls in the GPU-win region, so no GPU run was made.
  - **Profile:** FFTW (38–41%) and the exchange DGEMV (29–32%) dominate.

## 0.3.0 (tagged retroactively at the PR #2 merge, `8fba631`)

Managed MPI execution and per-rank evidence. The architecture (a link-time `zgemm_` interposer) and the numerical policy are unchanged from 0.2, including the `afb272e` range and overflow envelope. The contract is in [docs/CONTRACT-v0.3.md](docs/CONTRACT-v0.3.md).

### Added

- **Per-rank reports** (`VMB_REPORT_DIR`, `VMB_ATTEMPT_ID`, optional `VMB_EXPECT_WORLD_SIZE`).
  - Rank and size come from the Open MPI launcher environment; no MPI library is linked.
  - A library constructor claims the rank, and each rank publishes a versioned JSON report (`vmb.rank-report.v1`) at exit. Ranks that never call ZGEMM still publish a zero-call report.
  - Files are created with `O_EXCL|O_NOFOLLOW` through a held directory descriptor and published by hard link, so nothing is overwritten or redirected.
  - A malformed or contradictory configuration exits with status 78 before the program starts.
  - Metal is never initialised for reporting.
- **Per-rank telemetry** (`VMB_TELEMETRY=rank`).
- **`scripts/vmb_evidence.py`**: strict attempt aggregation (`vmb.attempt-evidence.v1`).
  - It checks every per-rank invariant before summing counters, and takes the maximum (not the sum) of the check ratios.
  - It rejects missing, duplicate, stale, mixed-attempt and mixed-binary evidence.
  - It reports evidence completeness, CPU-only or GPU-consumed execution, the shadow-check state and GPU qualification separately.
- **`scripts/make-binary-manifest.py`**: writes the reviewed `vasp-port.binary-manifest.v1`. The VASP port's managed runner uses it to select a relinked executable explicitly.
- **`tests/rank_probe.c` and `tests/test_rank_reports.py`**: 16 concurrent ranks, missing, killed and duplicate ranks, malformed rank information, unsafe directories, and invariant tampering.

### Changed

- **`scripts/relink-vasp.sh --port-root PORT_ROOT`** reads the toolchain from the port's own convention (`config/toolchain-defaults.txt` plus the host-local `private/toolchain.env`) and records `relink.txt`. This replaces the one-off, per-host edited copy of the script. The two-argument form keeps its old defaults.
- **Makefile.**
  - `make PORT_ROOT=…` selects the same toolchain.
  - Builds embed the source commit, a source-tree digest and a dirty flag.
- **`scripts/compare_runs.py`** also reads runs made by the port runner (`RUN_METADATA.txt`, `vmb-reports/`). It aggregates them with the same model, and reports effective NBANDS and stress differences.
- **Fail-closed reporting.** A literal `VMB_REPORT` or `VMB_TELEMETRY` path is refused when the world size is greater than 1, because every rank would overwrite it.
- **Text report.** `vmb.version=0.3`.

### Unchanged

- **Modes.** `VMB_MODE=off` is the default; `force` obeys every safety check and falls back exactly once; `auto` still has no shape regions.
- **Single-process compatibility.** The v0.1/v0.2 report formats are still parsed, and the 138 numerical cases and 12 Fortran ABI calls still pass.

## 0.2 (`7965920`, merged in PR #1)

- **Range and overflow safety.** Exponent-range envelope, bounded overflow of unscaled intermediates (`afb272e`) and fail-closed shadow checking.
- **Modes and telemetry.** `off`, `auto` and `force` modes, and aggregated shape telemetry.
- **Benchmark.** A shape-replay benchmark with one measured optimization.
- **Verification.** Si2 integration was verified on the `0344fdb` build.

## 0.1 (`d3be811`)

- First opt-in Metal ZGEMM backend, with a single-rank Si2 integration.

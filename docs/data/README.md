# docs/data

Extracts behind the tables in the `RESULTS` documents, as tab-separated files. Each file starts with `#` comment lines that say what it holds, how it was made and what its columns mean. The run files hold what each run wrote, unchanged. The replay files summarise each group of output files by its median, minimum and maximum. Nothing else is recomputed.

Files are named `<version>-<kind>.tsv`.

| Kind | What a row is | Versions |
| --- | --- | --- |
| `runs` | one VASP run | v0.1–v0.7, v0.8a–v0.8f, v0.9b, v0.9c, v0.10, v0.11b, v0.11c, v0.12a, v0.12b, v0.12c |
| `observables` | one pair of runs, with the largest differences in band edges, gaps and moments | v0.8b–v0.8e, v0.9b, v0.9c, v0.10, v0.11b, v0.11c, v0.12b |
| `census` | one operation, shape or call site in a profiled run | v0.4, v0.5, v0.8c, v0.8e |
| `fft-replays`, `replays` | one treatment of a replay without VASP | v0.5–v0.7, v0.8a–v0.8d, v0.9c |
| `calibration` | one class and subset of a calibration sweep: OpenBLAS's time over Accelerate's, warm and cold | v0.9c |
| `bitwise` | one shape and entry of v0.7's byte-for-byte check | v0.7 |
| `rank-reports` | one rank of one run: the backend's own report of what it saw and routed | v0.4–v0.7, v0.8a–v0.8e |
| `replay-hosts` | one step of a replay: the state of the host around it | v0.5–v0.7, v0.8a, v0.9c |
| `samples` | one symbol in a sampler dump of a running rank | v0.4–v0.6, v0.8a |
| `bench-summary`, `bench-raw` | one shape of the CPU-against-Metal benchmark, and one repetition of it | v0.2 |
| `zgemm-shapes` | one ZGEMM call shape VASP issued in a run | v0.2 |
| `summary` | one system and functional (v0.8e, v0.9b, v0.9c), one step (v0.8f) one rotation (v0.10, v0.11b, v0.11c, v0.12a, v0.12b) or one stage and measure (v0.12c): the mean of each build, the speedup and the pair ratios | v0.8e, v0.8f, v0.9b, v0.9c, v0.10, v0.11b, v0.11c, v0.12a, v0.12b, v0.12c |
| `pairs` | one comparison of two runs: `compare_runs.py` and the observables | v0.8f, v0.12c |
| `prediction` | one quantity of a held-out prediction: the weights, the phase speedups, the posted figure and the observation | v0.12c |
| `fold` | one PBE run against the 12-atom cell, energy per atom across cells that fold exactly | v0.8e |
| `profiles` | one profiled run: rank 0's time by library call | v0.8f |
| `converged`, `fixed-work` | one run to EDIFF (v0.8g, v0.9b), and one of `s331`'s HSE06 fixed work (v0.8g) | v0.8g, v0.9b |
| `validity`, `validity-steps` | one run of v0.11d's validity step at its last SCF step, and one SCF step of one of those runs | v0.11d |
| `energy` | one run's energy, from the Mac's power telemetry | v0.8g, v0.9b, v0.9c |
| `pbe-profile` | one sample window of `s331`'s PBE run: the time by library call | v0.8g |
| `power`, `power-idle` | one reading of the Mac's power telemetry, every 10 s: during v0.8g's runs on the MacBook (23–29 Nov 2026), during v0.9's windows on the Mac mini (23 Nov–3 Dec 2026), and v0.9's idle baseline | v0.8g, v0.9 |
| `powermetrics` | one `powermetrics` sample: CPU and GPU power, core activity, P-core frequency, thermal pressure | v0.8g |
| `power-events`, `power-check` | one sleep, wake or power-source event of macOS's power log; one run, checked against them | v0.8 |

## The `runs` extracts for v0.4–v0.8a

These were added afterwards (#52), from the run records that were still on disk, and share one set of columns. A row is one launch, in launch order, so a run that was stopped is listed too.

| Column | Meaning |
| --- | --- |
| `version` | the version or stage the run belongs to |
| `ledger` | the launch ledger the launch is recorded in |
| `launched_utc` | when the launcher recorded it |
| `label` | the run's label, as used in the `RESULTS` document |
| `case` | the input case |
| `manifest` | the binary manifest: which build ran |
| `ranks`, `ncore`, `kpar` | the run settings the launcher recorded |
| `binary` | the VASP variant (`std` or `gam`) |
| `outcome` | the runner's reason for the run's end: `completed` for a normal exit, a signal name for a stopped run, `no record` when the launch left no run directory or the label was launched again |
| `evidence` | the backend evidence status |
| `elapsed_s` | whole job, runner launch to exit |
| `loop_plus_s` | VASP's last `LOOP+` (real time); for a relaxation, the last ionic step's |
| `ionic_steps` | `LOOP+` lines printed |
| `scf_steps` | electronic steps printed, over all ionic steps |
| `toten_eV` | the last TOTEN printed |
| `load1_before`, `load1_after` | the 1-min load average in the host snapshot before and after the run |
| `busy_before`, `busy_after` | processes other than VASP at 30% of a core or more in that snapshot |

## The `replays` extracts for v0.5–v0.8a

Also added afterwards (#52), from the output files of `bench/blas_replay` and `bench/fftw_replay`. A replay runs BLAS calls or FFTs of the shapes VASP makes, without VASP. One file is one process's run of one configuration over a list of shapes; a row here groups the files of one replay, mode, configuration, shape and measure.

| Column | Meaning |
| --- | --- |
| `version` | the version or stage the replay belongs to |
| `replay` | the folder the replay wrote to, as the `RESULTS` document's replays are named |
| `bench` | `blas_replay` or `fftw_replay` |
| `mode` | `warm`, `cold`, `batch` or `exec`, where the file name has one |
| `config` | the library or variant label in the file name |
| `shape` | the shape's id in the replay's shape list |
| `op`, `dims`, `detail` | what the shape is: the operation, its dimensions, and its transposes, increments or sign |
| `calls`, `reps` | calls per repetition and repetitions inside one file |
| `measure` | `call` (a BLAS call), `exec` and `plan` (an FFT's execute and plan time), `gemv_per_vector` and `gemm_per_vector` (batch mode) |
| `per_call_us_median`, `_min`, `_max` | microseconds, over the `n` files of the group; each file's figure is its own median |
| `n`, `rounds`, `replicas` | files in the group, rounds, and processes run at once |
| `max_rel_err` | the largest error the files report against their reference |

- **Everything on disk is included,** also v0.7's replay that was stopped before a recalibration (`aborted/…`) and the timing files of its bitwise check.
- **`v0.7-bitwise.tsv`** is the byte-for-byte comparison itself: 33 results, all identical.

## The `census` extracts for v0.4 and v0.5

Also added afterwards (#52), from the census files of the profiled baseline runs on the 12-atom TiO2 cell. They are where the shares quoted in `RESULTS-v0.4.md` and `RESULTS-v0.5.md` come from: which BLAS calls and FFTs the time goes to before any route.

- **`v0.4-census.tsv`:** ZGEMM only, for eight runs: each run's total and its 40 largest shapes.
- **`v0.5-census.tsv`:** three runs: the HSE06 fixed-work run H1, and the PBE single point A1 and relaxation A8. Each has every BLAS operation, its largest shapes and call sites, and the FFT executes and plans.
  - **A1 and A8 were added for the manuscript's data request 01.** Their census files hadn't been written. They were made from the runs' rank profiles with v0.5's `vmb_shapes.py profile --top 15`, which reproduces H1's archived census exactly.
  - **A1's census doesn't reconcile with its first evidence file,** which v0.5a's aggregator marked `INVALID`. Its re-aggregation (`vmb-evidence.v05b.json`) is `COMPLETE` for all 8 ranks.
- **Seconds are summed over the 8 ranks,** as the census files give them. v0.8c's census is rank 0's.
- Each file's header defines its columns.

## The other extracts for v0.4–v0.8a

Added afterwards as well (#52). Each file's header defines its columns.

- **`rank-reports`:** every field of the backend's report for each rank of each run: the calls it saw, its timers, and the routes and caches the build had. The process block (process ids, host name, executable) is left out, and a library given as a path is written as its file name.
- **`replay-hosts`:** for each step of a replay, whether its driver classed the host as quiet or exploratory, how long it waited for a quiet host, and the load before and after. Read a replay figure together with its step's class.
- **`samples`:** the "top of stack" table of macOS `sample` dumps taken of two ranks during profiled runs: which function the samples ended in. The dumps' headers and binary-image lists aren't read out.
- **`v0.4-shared-host-*`:** v0.4's first session, run on a host shared with another workload: five runs (one of them the 56-atom Co3O4 cell, one stopped), with their ZGEMM census and sampler dumps. `RESULTS-v0.4.md` says these runs are superseded and not used; they are here for completeness, apart from the runs it reports.

## The extracts for the manuscript's data request 01

Added for `requests/laptop-data-request-01.md` in angzeli/vasp-saaski-paper (formerly `paper/` on the `paper-dev` branch), with the tools and formats above. Each file's header defines its columns.

- **`v0.6-samples.tsv`:** the direct link against Accelerate (`v06d-direct2`).
  - One rank each of three PBE single points (P1, P4, P5) and two HSE06 fixed-work runs (M1, M4).
  - Which rank isn't recorded: that build has no backend.
- **`v0.8a-samples.tsv`:** rank 0 of four runs of v0.8a's first night: `g331s` PBE on A and on `v07r`, and `g331g` HSE06 on A and on `v07r`.
- **`v0.8b-` to `v0.8e-rank-reports.tsv`:** as `v0.8a-rank-reports.tsv`, for every run of each stage that left rank reports.
  - **Not included:** `P-s331` (stopped), and v0.8d's stock `vasp_gam` runs (`E-…-K`).
  - **v0.8e so far:** its census run, block 1 and block 2's `s221` PBE runs, as of 21 Nov 2026.
- **How to read the samples:**
  - **Threads.** Each rank has two threads: the main thread, and PMIx's progress thread, whose samples all end in `kevent` while it sleeps.
  - **MPI waits** show on the main thread as Open MPI's polling loop (`opal_progress`, `mca_btl_sm_component_progress`), not as `kevent`. The v0.4 and v0.5 headers say otherwise.
  - **Unnamed lines.** Accelerate (`libBLAS.dylib`) and privately loaded libraries have no symbols. Their lines are kept whole in `symbol`, with `image` empty.

## The extracts for v0.1–v0.3

v0.1 to v0.3 are the Metal ZGEMM versions: complex matrix products sent to the GPU. Their records have their own form, so their files have their own columns (#58).

- **`v0.1-runs.tsv`, `v0.2-runs.tsv`, `v0.3-runs.tsv`:** two runs each of the 2-atom silicon case, one with the backend off and one with every ZGEMM call forced onto the GPU and checked against a CPU shadow. A row has the times, the energy, and the backend's counters: calls seen, sent to the GPU, consumed, checked, and failed. v0.1 and v0.2 ran on one rank on the MacBook; v0.3 ran on 16 ranks on the Mac mini.
- **`v0.2-bench-summary.tsv`, `v0.2-bench-raw.tsv`:** the shape-replay benchmark behind `RESULTS-v0.2.md` §3: OpenBLAS on the CPU against the Metal ZGEMM on 17 synthetic shapes, 7 repetitions each, in two sessions (`baseline`, and `hostconv` after that version's one optimisation). The summary has medians and quartiles per shape; the raw file has every repetition with the GPU path's stages.
- **`v0.2-zgemm-shapes.tsv`:** the 39 distinct ZGEMM shapes VASP issued in the forced run, with their counts and times. Dimensions only, no values.
- **Times in these runs aren't a speed comparison.** The forced runs include the shadow check, and the documents say so.
- **v0.3's whole-job time** here is the queue's elapsed time for the attempt. The runner's own figure, which `RESULTS-v0.3.md` quotes, isn't in the archived records.

## Notes

- **v0.8a** is the part of v0.8 before v0.8b's first run (17–18 Nov 2026): the precursors, the first series and the DGEMV gates of `RESULTS-v0.8.md` §2.1.
- **The files of v0.8b–v0.8g** were made with their stages. Their `runs` files carry more columns (pairs, comparisons, what each run declares), and their replay files have their own layouts. Their headers define them.
- **v0.10's three files** hold both of its stages, v0.10a and v0.10b, and both hosts: the Mac mini's rows first, in launch order, then the MacBook Pro's (a5). The `stage` column follows `RESULTS-v0.10.md` §1, and `outputs/v0.10` holds each finished run's `OUTCAR` and `OSZICAR`.
- **v0.11b's three files** hold the timed pairs on `vasp_ncl` (`RESULTS-v0.11.md` §5), with a host column: so far the Mac mini's 24 runs. Each pair's comparison is the chain's own, made when the pair ended and read from its check file; nothing is compared again. `outputs/v0.11b` holds each run's `OUTCAR` and `OSZICAR`. The untimed runs of v0.11a and of Phase B are not exported.
- **v0.11c's three files** hold the size series' timed pairs (`RESULTS-v0.11.md` §6), with a host column: so far the Mac mini's 30 runs, on `vasp_ncl` except F16s's six on `vasp_std`. They are read as v0.11b's are, from the chain's check files. `outputs/v0.11c` holds each timed run's `OUTCAR` and `OSZICAR`. The sizing runs and the profile of W3 are untimed and are not exported.
- **v0.11d's two files** hold the validity step of HSE06 on `vasp_ncl` (`RESULTS-v0.11.md` §7): the last state of its two runs, and every SCF step of both as `OSZICAR` prints it. The runs are untimed, so the files hold no time, and the runs' `OUTCAR` and `OSZICAR` are not exported. v0.11d has no timed run.
- **v0.12a's two files** hold D2 and D3 on the Mac mini (`RESULTS-v0.12.md` §2): 18 timed runs on `vasp_std`, made in the chain that v0.11 started. Each pair's verdict is the chain's own, and the differences beside it are recomputed on the fetched copies. There is no `observables` file yet: that check needs the runs' `vasprun.xml`, and the eigenvalue column stands in for it. `outputs/v0.12a` holds each run's `OUTCAR` and `OSZICAR`.
- **v0.12b's three files** hold PBE0 on `b12` on the Mac mini (`RESULTS-v0.12.md` §3): six timed runs on `vasp_std`, read as v0.11b's are, from the chain's check files. `outputs/v0.12b` holds each run's `OUTCAR` and `OSZICAR`.
- **v0.12c's four files** hold the NiO prediction on the Mac mini (`RESULTS-v0.12.md` §4): 14 runs on `vasp_std`, of which b1 is untimed and has no times. `pairs` carries the chain's verdict for the fixed-work pairs only; for the converged pairs it has the differences recomputed on the fetched copies, and the planned checks are owed. `prediction` is #81's model recomputed from the exported runs, beside the figures posted on #96. `outputs/v0.12c` holds the 13 timed runs' `OUTCAR` and `OSZICAR`. The sizing step's runs are untimed and are not exported.

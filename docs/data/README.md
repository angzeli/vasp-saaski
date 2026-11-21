# docs/data

Extracts behind the tables in the `RESULTS` documents, as tab-separated files. Each file
starts with `#` comment lines that say what it holds, how it was made and what its
columns mean. The run files hold what each run wrote, unchanged. The replay files
summarise each group of output files by its median, minimum and maximum. Nothing else
is recomputed.

Files are named `<version>-<kind>.tsv`.

| Kind | What a row is | Versions |
| --- | --- | --- |
| `runs` | one VASP run | v0.4–v0.7, v0.8a–v0.8d |
| `observables` | one pair of runs, with the largest differences in band edges, gaps and moments | v0.8b–v0.8d |
| `census` | one operation, shape or call site in a profiled run | v0.4, v0.5, v0.8c |
| `fft-replays`, `replays` | one treatment of a replay without VASP | v0.5–v0.7, v0.8a–v0.8d |
| `bitwise` | one shape and entry of v0.7's byte-for-byte check | v0.7 |
| `rank-reports` | one rank of one run: the backend's own report of what it saw and routed | v0.4–v0.7, v0.8a |
| `replay-hosts` | one step of a replay: the state of the host around it | v0.5–v0.7, v0.8a |
| `samples` | one symbol in a sampler dump of a running rank | v0.4, v0.5 |

## The `runs` extracts for v0.4–v0.8a

These were added afterwards (#52), from the run records that were still on disk, and
share one set of columns. A row is one launch, in launch order, so a run that was stopped
is listed too.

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

Also added afterwards (#52), from the output files of `bench/blas_replay` and
`bench/fftw_replay`. A replay runs BLAS calls or FFTs of the shapes VASP makes, without
VASP. One file is one process's run of one configuration over a list of shapes; a row
here groups the files of one replay, mode, configuration, shape and measure.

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

- **Everything on disk is included,** also v0.7's replay that was stopped before a
  recalibration (`aborted/…`) and the timing files of its bitwise check.
- **`v0.7-bitwise.tsv`** is the byte-for-byte comparison itself: 33 results, all
  identical.

## The `census` extracts for v0.4 and v0.5

Also added afterwards (#52), from the census files of the profiled baseline runs on the
12-atom TiO2 cell. They are where the shares quoted in `RESULTS-v0.4.md` and
`RESULTS-v0.5.md` come from: which BLAS calls and FFTs the time goes to before any route.

- **`v0.4-census.tsv`:** ZGEMM only, for eight runs: each run's total and its 40 largest
  shapes.
- **`v0.5-census.tsv`:** one HSE06 fixed-work run: every BLAS operation, its largest
  shapes and call sites, and the FFT executes and plans.
- **Seconds are summed over the 8 ranks,** as the census files give them. v0.8c's census
  is rank 0's.
- Each file's header defines its columns.

## The other extracts for v0.4–v0.8a

Added afterwards as well (#52). Each file's header defines its columns.

- **`rank-reports`:** every field of the backend's report for each rank of each run:
  the calls it saw, its timers, and the routes and caches the build had. The process
  block (process ids, host name, executable) is left out, and a library given as a path
  is written as its file name.
- **`replay-hosts`:** for each step of a replay, whether its driver classed the host as
  quiet or exploratory, how long it waited for a quiet host, and the load before and
  after. Read a replay figure together with its step's class.
- **`samples`:** the "top of stack" table of macOS `sample` dumps taken of two ranks
  during profiled runs: which function the samples ended in. The dumps' headers and
  binary-image lists aren't read out.
- **`v0.4-shared-host-*`:** v0.4's first session, run on a host shared with another
  workload: five runs (one of them the 56-atom Co3O4 cell, one stopped), with their
  ZGEMM census and sampler dumps. `RESULTS-v0.4.md` says these runs are superseded and
  not used; they are here for completeness, apart from the runs it reports.

## Notes

- **v0.8a** is the part of v0.8 before v0.8b's first run (17–18 Nov 2026): the precursors,
  the first series and the DGEMV gates of `RESULTS-v0.8.md` §2.1.
- **The files of v0.8b–v0.8d** were made with their stages. Their `runs` files carry more
  columns (pairs, comparisons, what each run declares), and their replay files have their
  own layouts. Their headers define them.
- **v0.1–v0.3** used an earlier harness with a different record and aren't covered.

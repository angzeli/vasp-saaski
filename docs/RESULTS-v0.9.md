# v0.9 results: a second host, the M5 Pro Mac mini

**Status: stage v0.9a (setup and gates, no timed run) done on 23 Nov 2026 (§1). v0.9b, the series on T, ran in the Mac mini's idle windows from 23 Nov to 2 Dec 2026, starting before the v0.8.0 release, and is done: the series, `C-v331`, `C-b12k884` and `s331`'s PBE and HSE06 (§2). v0.9c started on 2 Dec 2026: U's code, build and choices are done, and its plan is in §1. Step 2, the MacBook check, failed its gate (§3). On 3 Dec 2026 the user recorded #38 as a negative result and skipped step 6 (§1), and step 5's phase model (#81) was written down and tested post hoc on both hosts (§1, §3). Step 4, U against T on the Mac mini (window W7, 54 runs), ended on 3 Dec 2026: U is level with T on HSE06 and 4–5% slower on two PBE cases (§3). v0.9 is done, and released as v0.9.0 on 3 Dec 2026: the summary is §4.** The plan is #12's of 23 Nov 2026; each stage's detailed plan goes into §1 before any of its runs. Tracking: #12, #68 for v0.9a and #71 for v0.9b.

Before v0.9, every result came from one host, a MacBook Pro with an M3 Max. v0.9 repeats v0.8's measurements on a second, dedicated machine, a Mac mini with an 18-core M5 Pro. It asks whether T, v0.8's final configuration, still gains there with every choice made on the M3 Max, and whether U, with each choice derived on the Mac mini (#38), gains more.

| Stage | Purpose | Tracking |
| --- | --- | --- |
| v0.9a | Setup and gates on the Mac mini, with no timed run | #68 |
| v0.9b | The series, the converged headliners and `s331`'s pair, A against T | #71 |
| v0.9c | Calibration (#38), and U against T | #12, #38 |

## 1. Plan and setup

### Decisions of 23 Nov 2026, by the user
- **No rank scan.** v0.8's run settings carry over: 8 ranks, NCORE 1, KPAR 1 and the default NSIM, for every case. They are recorded, not tuned.
- **Two configurations:** T unchanged, as the M3 Max chose it, and U, calibrated on the Mac mini (#38).
- **T runs unchanged on the Mac mini.** #41's crash is attributed to libmalloc under memory pressure (#41, comments of 23 Nov 2026). The series' systems use 8 ranks and far less memory than that run's. `MallocLargeCache=0` is not used.
- **The MacBook's toolchain,** copied: GCC 16.1.0 and Open MPI 5.0.9 (the Mac mini had 16.2.0 and 5.0.11), PRRTE 4.1.0 (which the port runner names), and the MacBook's builds of OpenBLAS 0.3.34, ScaLAPACK 2.2.3 and FFTW 3.3.11. The Mac mini's Homebrew points at them for the duration of v0.9.
- **No second disk.** Run outputs stay on the Mac mini's internal disk, with a free-space gate at each launch.
- **The restart files** were copied while v0.8g's chain was running on the MacBook, throttled and at the lowest priority (below).

### Hosts

| | MacBook Pro (v0.1–v0.8) | Mac mini (v0.9) |
| --- | --- | --- |
| Chip | M3 Max, `Mac15,11` | M5 Pro, `Mac17,16` |
| Cores | 14: 10 Performance, 4 Efficiency | 18: 6 Super (16 MB L2), 12 Performance (8 MB L2) |
| Memory | 36 GB | 64 GB |
| macOS | 27.2 (26B5091g) | 27.2 (26B123) |
| Accelerate's `libBLAS` | `1006FBFE-09D3-3666-8BBD-7F00B6507BC8` | `7BA53698-3FCA-38CB-9112-35BAD3260015` |
| SME, SME2 | no | yes (also MTE, BF16, I8MM) |
| Command Line Tools | 27.0: clang 2100.3.34.2, ld 27037.1 | 27.2: clang 2100.4.1.1, ld 27106.1 |
| Disk | external Scratch disk for copies | internal only: 196 GB free of 460 GB |

### The toolchain on the Mac mini
Every library VASP loads is byte-identical to the one in the MacBook's v0.8 manifests:

| Library | Version | Same digest as the MacBook's |
| --- | --- | --- |
| GCC runtime (`libgfortran`, `libquadmath`, `libstdc++`) | 16.1.0 | yes |
| Open MPI (`libmpi`, `libmpi_mpifh`, `libmpi_usempif08`, `libmpi_usempi_ignore_tkr`) | 5.0.9 | yes |
| OpenBLAS, ScaLAPACK, FFTW (Homebrew) | 0.3.34, 2.2.3, 3.3.11 | yes (the MacBook's builds) |
| PRRTE (`libprrte`) | 4.1.0 | yes |
| ArmPL (`libarmpl_lp64`) | 26.07 | yes (`/opt/arm`, `2af76452…`) |

- **How:**
  - The MacBook's kegs were copied into the Mac mini's Cellar, beside its own GCC 16.2.0, Open MPI 5.0.11 and PRRTE 4.1.0_1.
  - Those three were unlinked, the copied kegs linked, and the formulae pinned. `brew cleanup` keeps linked kegs, and pinned ones are not upgraded.
  - The Mac mini's own builds of OpenBLAS, ScaLAPACK and FFTW are kept in the workspace.
  - The workspace's `toolchain/undo-switch.sh` restores all of it.
- **Outside VASP's computation, three libraries differ:** Open MPI's launch layer, hwloc 2.15.0 against 2.13.0, libevent 2.1.13_1 against 2.1.13, and a different build of PMIx 6.1.0.
- **The port runner's Python** is Homebrew's 3.14.10, against 3.14.6 on the MacBook. It only runs the runner's own scripts. The runner finds it as `/opt/homebrew/bin/python3`, a link added for v0.9 (the current formula no longer links that name). The Mac mini's shells put `/opt/homebrew/bin` last, so their `python3` is unchanged.
- **Also affected:** QE and the Mac mini's own VASP builds now load GCC 16.1.0 and Open MPI 5.0.9 as well.

### The executables: copied, not relinked (changed 23 Nov 2026, before any run)
- **Why the plan changed:** #12 planned relinks on the Mac mini from the port's objects. The Mac mini's Command Line Tools differ from the MacBook's (above), so a relink would rebuild libvmb into different machine code. The four v0.8 executables are copied instead, byte for byte.
- **New manifests** (`scripts/make-binary-manifest.py`, written on the Mac mini). Each records the Mac mini's libraries. Each has the same executable, toolchain, backend (commit, source digest and library digest) and aggregator as its source. Every runtime library resolves to the same file with the same digest.

  | Condition | Binary | Source manifest | v0.9 manifest | Executable |
  | --- | --- | --- | --- | --- |
  | A | `vasp_std` | `v06a-off` | `v09-off` | `10a4ad5eda24…` |
  | A | `vasp_gam` | `v08g-off` | `v09g-off` | `05a390e644dc…` |
  | T | `vasp_std` | `v08d1` | `v09-t` | `d3d87a9c26ed…` |
  | T | `vasp_gam` | `v08d1g` | `v09g-t` | `fea9c82117be…` |
- **Paths compiled into T:**
  - T's executables link the ArmPL FFTW shim by its absolute path.
  - T's libvmb names the FFT selection file, which names its NEON FFTW and its wisdom.
  - These are MacBook paths. They are recreated on the Mac mini, whose Desktop is not synced, with identical files: the shim `0837f0b6…`, `select-m3max-v1.txt` `670a6eea…`, the NEON FFTW `9e5c7058…` and `neon-patient-m3max.wis` `0ab7f93f…`.
  - The shim's ArmPL path links to `/opt/arm`'s identical library.

### Inputs and restart files
- **Inputs:** `cases/INPUTS.sha256` lists 128 files, all matching on the Mac mini. The file's digest is `608e0b29…`. #12 names `762ebfb9…`, the 104-file version of v0.8's plan of 17 Nov 2026; v0.8's later amendments added cases.
- **Restart files:** the MacBook's eight precursors (`W-*`, 2.7 GB), with their WAVECARs:

  | Donor | WAVECAR | Donor | WAVECAR |
  | --- | --- | --- | --- |
  | `W-b12` | `ac73c90e09fc…` | `W-g331s` | `9738d98b68be…` |
  | `W-b12k884` | `d8f8dff86d9b…` | `W-s221` | `a762ad433497…` |
  | `W-c14` | `a135ca5fad52…` | `W-s331` | `853e428ae17d…` |
  | `W-g331g` | `76587a38f987…` | `W-v331` | `2e409ef7b323…` |

  - **When:** copied 23 Nov 2026, 17:23:17–17:28:04 UTC, throttled to 10 MB/s at the lowest priority. rsync verified each file.
  - **The overlap:** the copy ran during v0.8g's run `Cv-v331-1-A` on the MacBook, so that run overlaps other activity on that host.

### Tools
- **The workspace** is on the Mac mini's local disk (`~/vasp-metal-gpu-v0.9`).
- **One host file per host** (`hosts/mini.env`, `hosts/macbook.env`), copied as `host.env`. No v0.9 tool hard-codes a host path. The host file also lists the paths compiled into T.
- **`tools/launch.sh`,** from v0.8's. It adds a free-space gate: at least 30 GB free on the runs disk.
- **`tools/chain09.zsh`,** from v0.8's series, converged and v0.8g drivers, with their checks unchanged:
  - steps: the series (`S-<sys>`), the converged headliners (`C-v331`, `C-b12k884`) and `s331`'s pair (`P-s331`);
  - blocks: B1 is block 1 of the series, B2 is `s221`, B3 the headliners, B4 `s331`'s pair;
  - `X-smoke`, the untimed smoke runs below.
- **`tools/timeouts09.txt`:**
  - The series' timeouts are 3× v0.8e's A run, rounded up to 100 s, and at least 600 s.
  - The converged runs' and `s331`'s lines come from v0.8g's A runs, by the same rule, before any of their runs. Until then, the driver refuses those steps.
- **Preflight, 23 Nov 2026:** `DRY=1 chain09.zsh ALL` checked all 88 launches of v0.9b. All passed, and every restart donor was found.
- **Space:**
  - v0.9b needs about 20 GB: 7.4 GB for the series (each restarted run stages its WAVECAR), about 2 GB for the converged runs, about 5.6 GB for `s331`'s, and 2.7 GB of restart files.
  - 196 GB is free.

### Correctness on the Mac mini (untimed)
- **The test suites at T's commit (`2f0136d`):** `make test`, `make test-armpl` (ArmPL at `/opt/arm`) and `make test-python` pass, with no compiler warnings.
- **The replays** (`replays/replays09.zsh`, no VASP, one thread) pass. The BLAS replay's inputs are exact multiples of 2^-15, so a correct result matches its reference exactly.

  | Library | Shapes | Largest error |
  | --- | --- | --- |
  | OpenBLAS, Accelerate, and the interposer with T's routes | 2,112 ZGEMM shapes of the v0.8 series; v0.8d's 8 tiny DGEMV shapes | 0, exactly |
  | Homebrew FFTW, ArmPL, the NEON FFTW (ESTIMATE) | the series' 16 complex grids | 8.6e-16 against the reference |
  | The NEON FFTW, PATIENT from T's wisdom | the selection's 4 complex grids | 6.9e-16 against the reference |
  | ArmPL and the NEON FFTW (both modes) | `vasp_gam`'s 4 real-to-complex grids | 3.3e-16 against Homebrew FFTW |

  - **T's wisdom:** the PATIENT wisdom written on the M3 Max is accepted on the M5 Pro.
  - **The real-to-complex criterion was added after the first run.** `fftw_replay` has no reference for real-to-complex transforms (it reports NaN), so those shapes are compared across libraries. The BLAS criterion and the complex-FFT criterion were fixed before the first run.
- **#41's guard,** with its full pass on the idle Mac mini:
  - The self-check caught 3 of 3 deliberate over-reads.
  - 28,596 cases, none faulted. They include the 64 cases with `k` near 66,000 that the light pass of 20 Nov 2026 had skipped.
  - The kit is now in the repository as `make test-zgemm-guard` (`tests/zgemm_guard/`). It cannot catch #41's fault itself: Guard Malloc replaces libmalloc, and each case runs in a fresh process.
- **Smoke runs** (`chain09.zsh X-smoke`, untimed): `b12` PBE (std) and `g331g` PBE (gam), once each on A and T.
  - **All four completed with COMPLETE evidence** and declared what the series' checks require. A declared everything off. T declared the route, the selection's digest `670a6eea9354` with 0 fallbacks, and the mode `kernel`.
  - **The serving rule:** on `g331g`, the selected library served 148,512 requests, the count of v0.8e's T runs on the MacBook, and the plan cache had 18,578 real-to-complex hits. On `b12` it served none, as the rule requires.
  - **Their times are not measurements.** The `g331g` runs overlapped the guard test.

### Not covered
- **The Mac mini's other software:** QE and its own VASP builds now run on the older GCC and Open MPI runtime, and were not re-tested.
- **Open MPI's launch layer:** hwloc, libevent and PMIx are not the MacBook's builds.

### v0.9b's plan (fixed 23 Nov 2026, before any of its runs)
**Changed 23 Nov 2026, by the user, before any v0.9b run:**
- **v0.9b starts before v0.8.0,** in the Mac mini's idle windows. #12 had it after v0.8.0. v0.8g's chain runs on the MacBook, a separate host, and is not affected.
- **8 ranks, confirmed.** Both hosts use v0.8's run settings: 8 ranks, NCORE 1, KPAR 1 and the default NSIM. They were fixed before any run, so only the host changes between the two hosts' results.
  - **The core mix still differs:** on the Mac mini, 8 ranks span its 6 Super cores and at least 2 Performance cores; the runner does not pin ranks.
  - **What the speedups mean:** they hold at this layout. v0.8f's NCORE 4 check shows they depend on it.
- **Block 1 is split across windows.** Each system's 12 runs stay in one session, but systems may run in different windows.

**Conditions:** A is `v09-off` (std) and `v09g-off` (gam); T is `v09-t` and `v09g-t` (above).

**Cases** (v0.8's inputs; the binary follows the system):

| System | PBE single point | HSE06 fixed work, restarted from | Binary |
| --- | --- | --- | --- |
| `b12` | `b12-k664-pbe-sp` | `b12-k664-hse-fw`, `W-b12` | std |
| `g331s` | `g331-pbe-sp` | `g331-hse-fw`, `W-g331s` | std |
| `g331g` | `g331-pbe-sp` | `g331-hse-fw`, `W-g331g` | gam |
| `v331` | `v331-pbe-sp` | `v331-hse-fw`, `W-v331` | gam |
| `c14` | `c14-k444-pbe-sp` | `c14-k444-hse-fw`, `W-c14` | std |
| `s221` | `s221-k334-pbe-sp` | `s221-k334-hse-fw`, `W-s221` | std |

The converged headliners (`v331-hse-conv` from `W-v331`, and `b12-k884-hse-conv` from `W-b12k884`) and `s331`'s pair (`s331-k224-pbe-sp`, and `s331-k224-hse-fw` from `W-s331`) follow #12. Their timeouts come from v0.8g's A runs, and each is added here before any of its runs.

**Order:** for each system, PBE A B B A A B, then HSE06 fixed work A B B A A B (2 SCF steps and forces), one launch at a time. Labels are `Se-<sys>-<pbe|hse>-<i>-<A|B>`, as in v0.8.

**Timeouts:** `tools/timeouts09.txt`, at 3× v0.8e's A run on the MacBook, rounded up to 100 s and at least 600 s. They only stop a hung run.

**Every run is checked as v0.8's were** (`tools/chain09.zsh`):
- **Completion:** it completes with COMPLETE evidence.
- **Declarations:** A declares everything off. T declares the route, the selection `670a6eea9354` with 0 fallbacks, and the mode `kernel`.
- **The serving rule:** on T, the selected library serves requests on `g331g`, `v331` and `c14`, and on `s221`'s HSE06 runs, and none on `b12` and `g331s`.
- **On T's HSE06 runs:** the fast path serves calls. On gam, the plan cache shows real-to-complex hits.
- **A failure stops its system;** the next system still runs. There are no retries.

**Agreement, as v0.8:**
- **Every pair** (runs 1/2, 4/3 and 5/6) must be `CPU A/B consistent` by `scripts/compare_runs.py` (`--fixed-work` for HSE06).
- **The observables** agree within 1 meV and 0.001 μB, and the fold within 1e-5 eV/atom.
- **Across hosts:** each condition's energy per atom is compared with the MacBook's, at the same threshold. This is reported, not a gate.

**Measures:**
- `LOOP+`, mean ± SD, with whole-job time beside it.
- The speedup is mean A over mean T, with the three pair ratios as its spread. Each is given beside the M3 Max's figure for the same case (`docs/RESULTS-v0.8.md` §2.5).

**Host rules:**
- One VASP run at a time, gated on memory (normal pressure, at least 20% free) and disk (at least 30 GB free). Host load is recorded before and after each run.
- Nothing else runs on the Mac mini during a chain, and no builds or tests either. The chain runs detached under `caffeinate`, needing neither the network nor Claude.

**Window 1 (23–24 Nov 2026, about 13 h; the Mac mini is idle until about 09:40 UTC):**
- **The chain:** `tools/chain09.zsh` with the steps `S-b12`, `S-g331g`, `S-v331`, `S-c14` and `S-g331s`, in that order. Its deadline is 24 Nov 2026, 09:10 UTC.
- **`b12` comes first:** #12 takes the Mac mini's own projection from its first `b12` runs.
- **The deadline rule:** a system starts only if its projection ends before the deadline.
  - **The projection:** the system's MacBook time (v0.8e's A and T runs, three each), times the Mac mini's measured ratio so far (1 before the first system), times 1.1.
  - **A skipped system** is left for the next window, and a system is never cut short.
  - **The MacBook times are** 6.0 h (`b12`), 1.8 h (`g331g`), 1.9 h (`v331`), 3.0 h (`c14`) and 4.1 h (`g331s`).
  - **Expected:** `b12`, `g331g` and `v331`, and `c14` if the Mac mini is about 15% faster.
- **Preflight:** all 60 launches of these five systems pass the runner's dry run on the Mac mini.
- **What remains:** the rest of block 1 runs with `s221` (block 2) in the next window long enough for it, about 35 h at the MacBook's speed.

**Added 23 Nov 2026, 22:03 UTC, during window 1, by the user: energy, measured as v0.8g measures it on the MacBook.** It is reported beside the times, never a gate.
- **The logger:** `tools/power09.zsh` reads the Mac mini's power telemetry every 10 s into `RUNS/power-09.tsv` (`ioreg -rn AppleSmartBattery`, `PowerTelemetryData`; no root, about 10 ms a read). The Mac mini has no battery but publishes the same telemetry as the MacBook. The logger stops when the chain does.
- **Mean power over an interval** is ΔAccumulatedSystemPowerIn ÷ ΔSystemPowerInAccumulatorCount, in mW, as in v0.8g. On the Mac mini the accumulators update about every 50 s, 60 samples at a time. Checked against `SystemPowerIn` during `Se-b12-hse-1-A`: 60.9 W against 61.0 W.
- **What it measures:** the DC input to the logic board, the 12 V rail after the Mac mini's internal power supply. On the MacBook, `SystemPowerIn` is the DC input from the adapter. Neither includes the losses before it, so the hosts are compared on DC input, not wall power.
- **Coverage:** `Se-b12-hse-1-A` (from 20:49 UTC) is covered only from 22:03 UTC, and every later run in full. A run shorter than a few accumulator updates, such as the PBE single points of `b12` and `c14` (about 16–28 s), is reported in aggregate only, if at all.
- **What is reported:** per run, the energy, the energy above an idle baseline, and the A/T energy ratio. The idle baseline is measured on the Mac mini, idle and in the same state, right after the chain.
- **Host rule:** the logger's reads are the one addition to "nothing else runs on the Mac mini during a chain".

### v0.9b's windows, and the changes made between them
Each change below was made before any run it affects. Each window started on the user's go.

| Window | Start, end (UTC) | Steps | Outcome |
| --- | --- | --- | --- |
| W1 | 23 Nov 20:46, 24 Nov 07:43 | `S-b12`, `S-g331g`, `S-v331`, `S-c14` | all 48 runs ok; `S-g331s` held back by the deadline rule (projected 13,936 s) |
| W2 | 24 Nov 18:14, 25 Nov 08:30 | `S-g331s`, `C-v331`, then v0.9c's census and calibration, then an idle baseline | all 18 timed runs ok |
| W3 | 25 Nov 18:03, 26 Nov 06:11 | `S-s221:1-9` | all 9 runs ok, about 3 h before the deadline |
| W4 | 26 Nov 17:53, 27 Nov 08:48 | `S-s221:10-12`, no deadline | all 3 runs ok |
| W5 | 27 Nov 18:00, 30 Nov 00:18 | `C-b12k884`, no deadline | all 6 runs ok |
| W6 | 30 Nov 11:12, 2 Dec 15:07 | `P-s331`, no deadline | all 8 runs ok |

**Window 2's first attempt (24 Nov 2026, not used).** A chain was started at 17:10 UTC without the user's go. The user stopped it at 17:26 UTC, after one completed run (`Se-g331s-pbe-1-A`) and part of a second. Everything it wrote was moved to the Mac mini's Trash: both run directories, their logs, and its lines in `power-09.tsv`, `power-09.log` and `launch-ledger.txt`, so that each of those ends with window 1 again. None of it is used.

**Changed 24 Nov 2026, by the user, before window 2:**
- **`C-v331` runs before `s221`.** The plan had `g331s` and `s221` together in one window of about 30 h, which the Mac mini doesn't have. `C-v331` fits beside `g331s` in 15 h.
- **`C-v331`'s timeout** is 12,400 s, by the plan's rule from v0.8g's three `Cv-v331` A runs (whole job 4,122.0, 4,112.1 and 4,109.5 s). Its MacBook time for the deadline rule is v0.8g's six runs, 22,381 s (`LOOP+`).
- **Window 2's driver** (`tools/window2.zsh`) runs the chain, then the census and the calibration plan and sweep (v0.9c's inputs: untimed census runs, and replays with no VASP), then a 30-minute idle baseline, each only if it fits before the deadline.

**Changed 25 Nov 2026, by the user:**
- **The idle baseline is 2.07 W,** window 2's 30 minutes (25 Nov, 08:00–08:30 UTC, `RUNS/power-idle-09-W2.tsv`), every interval quiet with the display off. An earlier measurement on the afternoon of 24 Nov is not used: macOS's background jobs made its intervals 3.3–9 W.
- **`s221` spans two windows.** Its 12 runs take about 26 h on the Mac mini, and each window is about 15 h. W3 runs runs 1–9 (PBE 1–6 and HSE06 1-A, 2-B, 3-B) and W4 runs 10–12 (HSE06 4-A, 5-A, 6-B). Each night's runs are whole pairs, so every pair runs within one window.
- **`tools/chain09.zsh` takes a run range** (`S-<sys>:F-L`, `C-<sys>:F-L`). A step with a range is checked before each of its runs instead of once: the run's MacBook time (v0.8e's `LOOP+`), times this chain's measured ratio so far (1 before its first run), times 1.1, must end before the deadline. A run that does not fit is held back, with the runs after it, for a later window. A step without a range behaves as before. `tools/test-split09.zsh` tests it with VASP stubbed out (all cases pass), and a dry run of both nights' 12 launches passed.
- **`tools/window09.zsh NAME STEP...`** is the detached driver for W3 onwards: `caffeinate`, the chain, the power logger beside it, and a deadline `HOURS` after the start (15 by default). It refuses to start if VASP or another chain is running.
- **W4 has no deadline** (`HOURS=0`): the user's decision that its three runs go whatever their length.

**Changed 27 Nov 2026, by the user, before window 5:**
- **`C-b12k884` runs over the weekend, with no deadline** (`HOURS=0`): its six runs take about 53 h on the Mac mini. The user set the start for 18:00 UTC, and a detached starter on the Mac mini launched it then.
- **`C-b12k884`'s timeout** is 157,300 s, by the plan's rule from v0.8g's three `Cv-b12k884` A runs (whole job 52,128.9, 52,186.6 and 52,963.9 s). Its MacBook time is v0.8g's six runs, 218,112 s (`LOOP+`); with no deadline it is only reported. A dry run of the six launches passed.

**Changed 30 Nov 2026, by the user, before window 6:**
- **`s331`'s PBE is n = 3,** A B B A A B, as v0.8g's `s331` PBE on the M3 Max. #12's plan had one pair. Its HSE06 fixed work stays one pair, 1-A and 2-B, as on the M3 Max.
- **All of `s331` runs in one chain,** window W6, with no deadline: the six PBE runs, then the HSE06 pair, about 52 h on the Mac mini. `tools/chain09.zsh`'s `P-s331` runs PBE 3-B, 4-A, 5-A and 6-B after 1-A and 2-B, launched and checked as they are.
- **`s331`'s timeouts** are 12,200 s (PBE) and 378,900 s (HSE06), by the plan's rule from v0.8g's A runs (PBE whole job 4,065.3, 4,026.8 and 4,048.2 s; HSE06 126,283.0 s). A dry run of the eight launches passed.

**What else used the Mac mini:**
- **The Claude desktop app** was open on the Mac mini from 24 Nov, 09:43 UTC, so through W2, W3 and W4. At W4's start it used about 28% of one core.
- **Before W4,** another project's VASP work (8 ranks) ran on the Mac mini from 26 Nov, 15:55 UTC. None of it was running when W4 started, but its load was still decaying at W4's first launch (one-minute load 14.7, five-minute 5.4).
- **During W4's last run** (`Se-s221-hse-6-B`), the Mac mini was in use from about 07:30 UTC on 27 Nov until the run ended: power rose from about 61.5 W to 67–70 W, and Activity Monitor, Spotlight and the Logitech agent were busy when the run ended. Its time was not affected (§2).

### v0.9c's plan (fixed 2 Dec 2026, before any of its VASP runs)
The user approved #12's steps 1–3 on 2 Dec 2026, with U linked on the MacBook. Step 4's run list and the converged runs (steps 5–6) are decided later, each before its runs.

**Untimed profiles, before this plan (2 Dec 2026, the user's go).** One T run of `g331g` HSE06 fixed work on each host (`Pf-g331g-hse-T`), with macOS `sample` on rank 0 in back-to-back 20 s windows, split by phase (under `elmin_` or `force_and_stress_`).
- **T's forces took 229 s on both hosts** in these runs (the sampler added about 14%). In them, the selected NEON FFTW with the M3 Max's wisdom (30% of the forces) took 1.07× the MacBook's time on the Mac mini, the tiny DGEMV kernel 1.14×, and VASP's own code 0.93×.
- **Both runs end at −1190.99371621 eV.** The MacBook's SCF steps were slowed by other load (U's build, below, and the desktop app), so only the forces are compared.

**The code (#12 step 1).**
- **#38's routing table, loader and calibration tool** (branch `v0.9c-38-routing`, `c873619`) and #41's review (`39bc054`) are merged with main as `v0.9c-dev` (`0b4ddc7`). Two conflicts were resolved: `scripts/relink-vasp.sh`'s usage range, and `docs/CONTRACT-v0.3.md`, unwrapped as #80.
- **`make test`, `make test-python` and `make test-armpl` pass** on both hosts. On the Mac mini they need Homebrew's Python 3.14 first on the path, because `/usr/bin/python3` is 3.9.
- **The runner strips `VMB_*` settings,** so each host's choices are build defaults: `ROUTING_TABLE_DEFAULT`, `FFT_SELECT_DEFAULT` and `DGEMV_TINY_DEFAULT`.
- **U's executables:** libvmb from `0b4ddc7` with the Mac mini's three choices, relinked on the MacBook from T's 321 objects with T's toolchain (`tools/prep09u.zsh` in the MacBook's v0.9 workspace, as v0.8's `prep08d.zsh` built T), and copied to the Mac mini unchanged.
  - Manifests `v09-u` (`vasp_std`, `b5e0b673…`) and `v09g-u` (`vasp_gam`, `8297ebb8…`); library `f609d297…`; aggregator `aggregators/vmb_evidence-v09u.py`.
  - The Mac mini's files are in `~/vasp-metal-gpu-v0.9/u/`, recreated at the same path on the MacBook so that the relink pins their digests.
  - The runner's preflight passes for all 16 launches U could make (7 systems on PBE and HSE06, and both converged cases).

**U's choices, beside T's (#12 step 3).** Each was derived on the idle Mac mini with no VASP running.

| Choice | T (M3 Max) | U (Mac mini) | How U's was found |
| --- | --- | --- | --- |
| DGEMV, strided | Accelerate | Accelerate | `scripts/vmb_calibrate.py` (W2, 25 Nov; `RUNS/calib38`) |
| DGEMV, unit stride | Accelerate up to 1 MiB | Accelerate up to 512 KiB | the same sweep: the 1 MiB bucket passes warm (4.88×) but not cold (1.01×) |
| DGEMM | Accelerate | Accelerate | the same sweep |
| ZGEMM rule | n≥24, m≥32, k≥56 | n≥48, m≥128, k≥56 | the same sweep; all 6 census shapes fall under both rules |
| Fast path's mode | `kernel` | `kernel-strided` | v0.8d's replay, unchanged (`tools/tinyreplay09.zsh`): the kernel passes on strided calls (0.485× warm, 0.704× cold) and fails on unit-stride ones (1.196× warm, 0.977× cold; it needs ≤ 0.85× warm) |
| FFT selection: problems | 6 | the same 6 | `tools/fftsel09.zsh`, T's candidates: NEON FFTW PATIENT below ArmPL in W64 and no slower in C64 (`RUNS/calib-u`) |
| FFT selection: wisdom | planned on the M3 Max (`0ab7f93f…`) | planned on the Mac mini (`64d37a1c…`) | the same replay |

- **`vasp_gam`'s tiny DGEMV calls leave the kernel on U** and go to Accelerate. `vasp_std`'s strided calls stay in it.
- **The FFT selection lists the same problems; only the plans differ.** `select-mini-v1.txt` is `a550ec64…`.

**Step 2, the MacBook check (#12 item 2).**
- **The calibration sweep on the M3 Max,** with the Mac mini's plan: the same shapes and weights (`RUNS/calib38-m3` on the MacBook). Its table is compared with T's choices, and each difference is explained.
- **U's library with the M3 Max's choices** (that table, `select-m3max-v1.txt` and `kernel`), relinked as `vasp_std` with `tools/prep09u.zsh`, against T (`v08d1`), on `b12` PBE and then HSE06 fixed work from `W-b12`, A B B A A B, n = 3 (A is T).
- **It passes when U is no slower than T:** within 3% in every pair, v0.8c's definition.
- **One detached chain on the MacBook,** about 4 h, started on the user's word when the MacBook can be left quiet. The sweep refuses rounds that start busy.

**Step 4, U against T on the Mac mini, by #12's rule:** a system qualifies when its runs reach a class where U's choice differs from T's.
- **The fast path:** every `vasp_gam` HSE06 run (`g331g`, `v331`), whose tiny calls are unit stride.
- **The FFT wisdom:** every run whose plans come from the selection. On T these are `g331g`, `v331`, `c14` and `s221`'s HSE06 (`tools/chain09.zsh`'s serving rule).
- **DGEMV unit stride from 512 KiB to 1 MiB:** 14 shapes, 0.2% of the census weight. Which systems reach them is found per run before the list is drawn up.
- **ZGEMM:** no census shape lies between the two rules.
- **The run list,** with its machine time, is presented to the user before it starts.

**Step 4's run list (the user's decisions of 2 Dec 2026, before its runs).** Each census run's calls and time in the classes where U differs were measured from its rank profiles (`RUNS/calib-u/classes09.txt`). The share of T's time on calls U handles differently is an upper bound on what U can change, not a prediction.

| System | PBE | HSE06 |
| --- | --- | --- |
| `g331g` | about 10% (FFT) | about 39% (FFT, unit-stride tiny calls) |
| `v331` | about 10% (FFT) | about 39% (FFT, unit-stride tiny calls) |
| `s221` | none | about 41% (FFT) |
| `c14` | about 40% (FFT, DGEMV 512 KiB–1 MiB) | about 0.2% |
| `b12` | about 8% (DGEMV 512 KiB–1 MiB) | about 0.01% |
| `g331s` | none | none |

- **The runs:** `g331g`, `v331`, `c14` and `b12`, PBE then HSE06 fixed work, then `s221`'s HSE06, each A B B A A B, n = 3 (A is T, `v09-t` / `v09g-t`; B is U, `v09-u` / `v09g-u`). That is 54 runs, about 25 h on the Mac mini, labels `Ue-<sys>-<pbe|hse>-<i>-<A|B>`.
- **`c14` and `b12` HSE06 are kept as near-controls** (the user's decision): U changes almost nothing there, so they show whether U's library costs time where its choices don't matter.
- **Not run:** `g331s` and `s221`'s PBE (no class differs), and `s331` (not in the census; on T it serves no selected FFT problem and makes only strided tiny calls).
- **One chain with no deadline, window W7** (the user's decision), started before step 2's MacBook check (the hosts are separate).
- **`tools/chain09.zsh`'s step `U4`** checks each U run's declaration (`accelerate true+kinds libarmpl_lp64.dylib n>=48,m>=128,k>=56 stride+small/accelerate sel:a550ec648a4b tiny:kernel-strided`) and its routing table (loaded, `b90ecd55…`, nothing overridden). U serves the same FFT problems as T. Its `vasp_gam` HSE06 runs are not required to serve tiny calls. The runner's preflight passes for all 54 launches.
- **Converged runs (step 6)** are decided from these results: `C-v331` is the likely candidate (about 5 h), and `C-b12k884` is likely skipped.

### Decisions of 3 Dec 2026, by the user
Made after step 2's MacBook check and its process-count test (§3), with W7 at 53 of 54 runs. U's HSE06 cases then stood at T/U 0.999–1.006 (pairs 0.998–1.012), and its PBE losses at 0.95–0.96 on `b12` and `c14`.
- **#38 is recorded as a negative result.** Per-machine calibration by replay is not adopted: its table failed step 2's gate on the M3 Max, and on the Mac mini U gained nothing on HSE06. T's rules stay the built-in defaults on every host. The routing-table loader stays, so a table can still override them.
- **Step 6 is skipped:** no converged runs on U.

### The phase model (#81; fixed 3 Dec 2026, before any of its figures were computed)
Step 5, on the user's go of 3 Dec 2026. With no converged run on U, #81's fallback applies: the model predicts T's converged speedups from T's fixed work. Both hosts' converged results (v0.8g, §2) were known when it was written, so every figure it gives is post hoc.

**The model.** A converged HSE06 run's speedup, T over A, from the phases of A's converged runs and the phase speedups of the same host's fixed work:

S_pred = 1 / (w_steps / s_steps + w_after / s_after), with w_steps + w_after = 1

- **The phases,** from each run's `OUTCAR` and the runner's whole-job time (`elapsed_s`, launch to exit):
  - *the steps:* the sum of the `LOOP:` lines (the SCF steps);
  - *after the steps:* `LOOP+` minus the steps (the forces and the rest of the ionic step);
  - *outside `LOOP+`:* the whole job minus `LOOP+` (startup and teardown). By this rule it is folded into the steps' phase.
- **The weights,** w, from A's three converged runs: each phase's share of their mean whole-job time.
- **The speedups,** s, from the HSE06 fixed work on the same host (2 SCF steps and the forces, three runs per build): mean A over mean T, per phase.
- **The observed speedup:** mean A over mean T of the converged runs' whole-job times.
- **The error:** S_obs / S_pred − 1.
- **Reported beside it:**
  - #81's naive estimate, the fixed work's step speedup s_steps;
  - the fixed work's own speedup, `LOOP+`, the figure the series reports.

**The cases.** `b12` (converged at 8×8×4, fixed work at 6×6×4) and `v331` (Γ, both):
- on the M3 Max, the back-test: v0.8g's converged runs and v0.8e's fixed work;
- on the Mac mini: v0.9b's converged runs (`C-b12k884`, `C-v331`) and its fixed work.

The model is not changed after its figures are seen. A revised model would be tested again in v0.10b, which carries the prospective test.

## 2. v0.9b: A against T on the Mac mini

### Times: the series and the converged runs
`LOOP+` in seconds, mean ± SD of three runs per condition. The speedup is mean A over mean T, with the pair ratios (1/2, 4/3, 5/6) as its spread. The M3 Max's figure is v0.8e's (`docs/RESULTS-v0.8.md` §2.5; `b12` PBE from its second rerun) and, for `s331`, `C-v331` and `C-b12k884`, v0.8g's runs, from their OUTCARs. `s331`'s HSE06 fixed work is one pair on both hosts (§1), so it has no SD and one pair ratio.

| System | Functional | A | T | Speedup | Pairs | Whole job | M3 Max |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `b12` | PBE | 25.59 ± 0.13 | 16.40 ± 0.11 | **1.56×** | 1.563, 1.555, 1.563 | 1.52× | 1.39× |
| `b12` | HSE06 | 4,548.5 ± 25.4 | 1,635.7 ± 0.6 | **2.78×** | 2.777, 2.767, 2.798 | 2.78× | 2.82× |
| `g331s` | PBE | 771.5 ± 14.6 | 726.1 ± 10.4 | **1.06×** | 1.076, 1.042, 1.070 | 1.06× | 1.02× |
| `g331s` | HSE06 | 1,663.4 ± 14.9 | 944.0 ± 3.0 | **1.76×** | 1.776, 1.764, 1.746 | 1.76× | 1.86× |
| `g331g` | PBE | 329.3 ± 0.4 | 289.5 ± 0.2 | **1.14×** | 1.137, 1.136, 1.139 | 1.14× | 1.06× |
| `g331g` | HSE06 | 664.0 ± 2.6 | 558.5 ± 1.8 | **1.19×** | 1.188, 1.198, 1.181 | 1.19× | 1.23× |
| `v331` | PBE | 363.3 ± 2.6 | 316.9 ± 0.4 | **1.15×** | 1.155, 1.141, 1.143 | 1.14× | 1.06× |
| `v331` | HSE06 | 655.8 ± 3.8 | 551.1 ± 1.3 | **1.19×** | 1.182, 1.196, 1.192 | 1.19× | 1.22× |
| `c14` | PBE | 27.20 ± 0.71 | 19.84 ± 0.47 | **1.37×** | 1.378, 1.355, 1.379 | 1.35× | 1.27× |
| `c14` | HSE06 | 2,072.3 ± 2.6 | 988.5 ± 1.4 | **2.10×** | 2.097, 2.096, 2.096 | 2.09× | 2.11× |
| `s221` | PBE | 263.3 ± 1.0 | 236.4 ± 0.3 | **1.11×** | 1.117, 1.116, 1.107 | 1.11× | 1.06× |
| `s221` | HSE06 | 21,323.5 ± 356.9 | 10,606.0 ± 9.2 | **2.01×** | 1.972, 2.036, 2.023 | 2.01× | 2.13× |
| `s331` | PBE | 2,980.3 ± 16.5 | 2,833.1 ± 12.4 | **1.05×** | 1.053, 1.052, 1.051 | 1.05× | 1.03× |
| `s331` | HSE06 | 111,128.8 | 58,115.4 | **1.91×** | 1.912 | 1.91× | 2.01× |
| `v331` | HSE06, converged (`C-v331`) | 3,692.5 ± 11.6 | 3,034.5 ± 5.4 | **1.22×** | 1.219, 1.214, 1.218 | 1.22× | 1.23× |
| `b12` at 8×8×4 | HSE06, converged (`C-b12k884`) | 46,541.8 ± 251.6 | 18,619.6 ± 102.6 | **2.50×** | 2.494, 2.488, 2.517 | 2.50× | 2.58× |

- **On PBE, T gains more on the Mac mini** than on the M3 Max, on every system: by 0.03× (`s331`) to 0.17× (`b12`).
- **On HSE06, T gains slightly less,** by 0.01× (`c14`, `C-v331`) to 0.12× (`s221`). `b12`, `c14` and `C-v331` are within 0.04× of the M3 Max, `C-b12k884` is 0.08× below it and `s331` 0.10×.
- **The converged runs,** v0.8's headline measure, gain 2.50× (`C-b12k884`) and 1.22× (`C-v331`) on the Mac mini, against 2.58× and 1.23× on the M3 Max.
- **Every choice in T was made on the M3 Max.** Whether choices made on the Mac mini recover the HSE06 gap is v0.9c's question (U against T).
- **`s221`'s A runs spread more than its T runs.** W3's A run took 20,915 s, and W4's two took 21,575 s and 21,480 s, about 3% longer. T's three were within 18 s of each other across both nights. From W3's pair alone the speedup is 1.97×.
- **`Se-s221-hse-6-B`** ran while the Mac mini was in use (§1). Its `LOOP+` was 10,615.5 s, against 10,605.2 and 10,597.3 s for the other two T runs, so its time is kept.
- **`s331`'s HSE06 gains 1.69× per SCF step and 2.28× in the forces after them,** against 1.71× and 2.55× on the M3 Max (`docs/RESULTS-v0.8.md` §2.7). Its two steps take 30,584 and 30,524 s on A and 18,083 and 18,078 s on T, and the rest of `LOOP+` 50,021 s and 21,955 s. Most of its gap to the M3 Max is in the forces: at the M3 Max's 2.55× there, its speedup would be 1.99×.

### The Mac mini against the M3 Max
Each condition's Mac mini time as a fraction of the M3 Max's, for the same case (mean `LOOP+`):

| System | PBE, A | PBE, T | HSE06, A | HSE06, T |
| --- | --- | --- | --- | --- |
| `b12` | 0.99 | 0.89 | 0.87 | 0.88 |
| `g331s` | 0.79 | 0.76 | 0.87 | 0.92 |
| `g331g` | 0.77 | 0.71 | 0.90 | 0.92 |
| `v331` | 0.77 | 0.71 | 0.90 | 0.92 |
| `c14` | 0.97 | 0.89 | 0.87 | 0.87 |
| `s221` | 0.80 | 0.76 | 0.88 | 0.94 |
| `s331` | 0.74 | 0.72 | 0.88 | 0.92 |
| `v331`, converged | | | 0.90 | 0.91 |
| `b12` at 8×8×4, converged | | | 0.89 | 0.92 |

- **The Mac mini is faster on every case** except `b12`'s PBE on A, which is about even.
- **On HSE06, A gains more from the Mac mini than T does,** except on `c14`, where both gain alike. This is the same gap as above, seen from the host's side.

### Correctness
- **Every pair agrees.** All 46 pairs are `CPU A/B consistent` (`tools/check09.py`) and every observable agrees exactly. The largest energy difference within a pair is 1.1e-8 eV/atom (`C-b12k884`), and the largest |dF| is 1e-6 eV/Å (`g331g` HSE06, `v331`, `C-v331`, `s331` HSE06). `RUNS/check-W1.txt`, `check-W2.txt`, `check-s221.txt`, `check-W5.txt` and `check-W6.txt` hold the output. `check09.py` checks three pairs per case, so `s331`'s one HSE06 pair was checked with its functions, the same `compare_runs.py --fixed-work` and observables.
- **Across hosts,** each run's final energy per atom matches the M3 Max's runs of the same case and condition, well inside the 1e-5 eV/atom threshold. The largest difference is 2.0e-8 eV/atom (`C-b12k884`), the size of the differences between its repeats on one host (up to 1.5e-8 eV/atom on the M3 Max, 2.0e-8 on the Mac mini). Among the fixed-work runs it is 1.7e-9 eV/atom (`b12` HSE06).
- **Every run passed the chain's checks:** COMPLETE evidence, the declarations, the serving rule and the fast path. `C-v331`'s runs converged in 16 SCF steps and `C-b12k884`'s in 12, on both conditions, as on the M3 Max.
- **`s331`** (W6): all six PBE runs end at the same energy, −965.77043242 eV, which is also that of v0.8g's six runs on the M3 Max, in 18 SCF steps. The HSE06 pair ends at −1190.37751251 eV (A) and −1190.37751252 eV (T), against −1190.37751250 and −1190.37751245 eV on the M3 Max: at most 6.5e-10 eV/atom apart. Its pairs check ran after W6 ended, so that nothing read the run directories during the timed HSE06 runs.

### Energy
Measured as §1 describes: mean DC input power over the accumulator updates inside each run, times its elapsed time. The A/T ratio is mean A energy over mean T energy, with the pair ratios as its spread. Above the 2.07 W idle baseline, every ratio is within 0.007× of the whole-machine figure, so only the whole-machine figure is given.

| System | Functional | A: W, Wh per run | T: W, Wh per run | A/T energy | Pairs | A/T time |
| --- | --- | --- | --- | --- | --- | --- |
| `b12` | HSE06 | 64.4, 81.46 (n 2) | 69.4, 31.56 | **2.58×** | –, 2.546, 2.614 | 2.78× |
| `g331s` | PBE | 62.7, 13.55 | 65.9, 13.42 | **1.01×** | 0.945, 1.025, 1.056 | 1.06× |
| `g331s` | HSE06 | 62.0, 28.79 | 65.3, 17.25 | **1.67×** | 1.732, 1.653, 1.623 | 1.76× |
| `g331g` | PBE | 67.1, 6.20 | 62.5, 5.09 | **1.22×** | 1.240, 1.188, 1.228 | 1.14× |
| `g331g` | HSE06 | 67.1, 12.46 | 62.2, 9.72 | **1.28×** | 1.286, 1.222, 1.340 | 1.19× |
| `v331` | PBE | 66.5, 6.78 | 67.4, 6.01 | **1.13×** | 1.113, 1.116, 1.158 | 1.15× |
| `v331` | HSE06 | 67.4, 12.34 | 61.9, 9.55 | **1.29×** | 1.334, 1.217, 1.331 | 1.19× |
| `c14` | HSE06 | 65.3, 37.61 | 67.1, 18.47 | **2.04×** | 2.036, 2.038, 2.035 | 2.10× |
| `s221` | PBE | 65.6, 4.84 | 69.0, 4.59 | **1.06×** | 0.957, 1.103, 1.107 | 1.11× |
| `s221` | HSE06 | 61.3, 363.46 | 61.6, 181.44 | **2.00×** | 1.962, 2.023, 2.025 | 2.01× |
| `s331` | PBE | 66.6, 55.52 | 65.7, 52.10 | **1.07×** | 1.057, 1.059, 1.082 | 1.05× |
| `s331` | HSE06 | 60.5, 1,867.39 | 64.4, 1,040.09 | **1.80×** | 1.795 | 1.91× |
| `v331` | HSE06, converged (`C-v331`) | 67.6, 69.45 | 66.5, 56.15 | **1.24×** | 1.224, 1.225, 1.262 | 1.22× |
| `b12` at 8×8×4 | HSE06, converged (`C-b12k884`) | 62.1, 803.50 | 66.3, 343.17 | **2.34×** | 2.359, 2.317, 2.349 | 2.50× |

- **Not covered:** `b12` and `c14` PBE (16–28 s runs, shorter than a few accumulator updates), and `Se-b12-hse-1-A`, which started before the logger (§1). `b12` HSE06's A mean is of runs 4 and 5.
- **Corrected 3 Dec 2026, when the data were archived** (`docs/data/v0.9b-energy.tsv`). Each run's window is now its runner's start and end, for every run.
  - `b12` HSE06's T figures were first computed from the chain log's times, whose window for `Se-b12-hse-3-B` took in an accumulator update from before the run: 69.1 W, 31.42 Wh and 2.59× (pair 4/3 2.582).
  - No other figure in this table changed.
  - Three T times in the times table were also rounded twice, and are corrected by 0.1 s each: `g331g` PBE (with its SD, now ±0.2) and HSE06, and `v331` PBE.
- **`s221` HSE06 is adjusted (the user's decision of 27 Nov 2026).** `Se-s221-hse-6-B` ran while the Mac mini was in use (§1). Its energy is taken at the other two T runs' mean power, 61.57 W, times its elapsed time: 181.6 Wh, against 199.9 Wh measured (67.75 W). As measured, the A/T energy is 1.94× (pairs 1.962, 2.023, 1.840).
- **The PBE figures of `g331s` and `s221` are rough.** Their runs get 9–15 and 4–5 accumulator updates. Their pair 1/2 ratios, below 1, come from the first run of a window drawing less power: `Se-g331s-pbe-1-A` (W2) at 56.3 W and `Se-s221-pbe-1-A` (W3) at 60.0 W, against 64–70 W for the runs after them.
- **The energy gain follows the time gain.** Where the two differ, T drew less power than A (`g331g` and `v331` HSE06, `s331` PBE) or more (`b12` HSE06, `g331s`, `s331` HSE06, `C-b12k884`).
- **`s331`'s HSE06 runs at two power levels:** its SCF steps at 63.2 W (A) and 68.4 W (T), then the forces at 57.2 W and 58.0 W. In each run the change falls where its second SCF step ends (about 09:00 UTC on 1 and 2 Dec), so it comes from the run, not from other use of the Mac mini.
- **Against the M3 Max, on v0.8g's runs** (`docs/RESULTS-v0.8.md`): `C-b12k884` 2.34× against 1.94×, `C-v331` 1.24× against 1.20×, and `s331` 1.07× against 1.03× (PBE) and 1.80× against 1.57× (HSE06). On the M3 Max, T draws 33% more power than A on `C-b12k884` (77.1 W against 58.0 W), 28% more on `s331`'s HSE06 (69.7 W against 54.6 W) and 2.5% more on `C-v331`. On the Mac mini it draws 7% and 6.5% more, and 1.6% less, so its energy gain stays closer to its time gain.
- **The M3 Max** has no energy figures for v0.8e's series.

### Predicting the Mac mini from the M3 Max
Analysed on 2 Dec 2026, after v0.9b's runs, from the `LOOP:` and `LOOP+:` lines of the HSE06 fixed-work runs on both hosts (v0.8e's and v0.8g's on the M3 Max). Each run has two SCF steps (`LOOP:`). "Forces" is the rest of `LOOP+`, mostly the exact-exchange forces (`docs/RESULTS-v0.8.md` §2.7). Each figure is a mean of three runs per condition, one for `s331`.

**Where the hosts differ.** Each phase's Mac mini time as a fraction of the M3 Max's, and each phase's speedup (A over T) on both hosts:

| System | Atoms | A, SCF steps | A, forces | T, SCF steps | T, forces | SCF steps, speedup (M3 Max, Mac mini) | Forces, speedup (M3 Max, Mac mini) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `b12` | 12 | 0.87 | 0.87 | 0.88 | **0.87** | 2.45×, 2.41× | 3.44×, 3.41× |
| `c14` | 14 | 0.87 | 0.87 | 0.88 | **0.87** | 1.89×, 1.88× | 2.44×, 2.43× |
| `g331s` | 108 | 0.86 | 0.88 | 0.88 | **0.98** | 1.60×, 1.56× | 2.35×, 2.12× |
| `g331g` | 108 | 0.90 | 0.89 | 0.90 | **0.97** | 1.22×, 1.23× | 1.23×, 1.12× |
| `v331` | 107 | 0.90 | 0.89 | 0.89 | **0.98** | 1.22×, 1.23× | 1.23×, 1.11× |
| `s221` | 48 | 0.89 | 0.87 | 0.91 | **0.98** | 1.82×, 1.78× | 2.68×, 2.39× |
| `s331` | 108 | 0.89 | 0.87 | 0.89 | **0.98** | 1.71×, 1.69× | 2.55×, 2.28× |

- **The Mac mini takes 0.86–0.91 of the M3 Max's time in every phase of both builds, except T's forces on the cells of 48 atoms or more, where it takes 0.97–0.98.** On `b12` and `c14`, T's forces gain from the Mac mini as much as A's do.
- **So the SCF steps gain alike on both hosts,** within 0.04×, and so do `b12`'s and `c14`'s forces. The forces of the larger cells gain 0.11–0.29× less on the Mac mini. This is the HSE06 gap in the times above.
- **Not explained yet:** why T's forces on the larger cells barely gain from the Mac mini. The rate of T's tiny-kernel calls does not separate the two groups: 0.73–1.10 million per second of `LOOP+` on the larger cells, against 0.91 million (`c14`) and 1.48 million (`b12`) on the small ones (each case's run 2-B, from the chain logs). An untimed profile of T's forces on `g331g` on both hosts would show which routine does not gain. It has not been run.

**Leave-one-out prediction.** Each case's Mac mini speedup is predicted from its own M3 Max times and the other six cases' host ratios (mean Mac mini over M3 Max time, for A and for T). The error against the measured speedup is in brackets:

| System | Mac mini, measured | The M3 Max's speedup | Host ratio, whole run | Host ratio, per phase | Per phase, same size group |
| --- | --- | --- | --- | --- | --- |
| `b12` | 2.781× | 2.822× (+0.041) | 2.718× (−0.063) | 2.711× (−0.070) | 2.802× (+0.021) |
| `c14` | 2.096× | 2.111× (+0.014) | 2.030× (−0.066) | 2.021× (−0.075) | 2.080× (−0.016) |
| `g331s` | 1.762× | 1.858× (+0.096) | 1.800× (+0.038) | 1.800× (+0.038) | 1.783× (+0.021) |
| `g331g` | 1.189× | 1.227× (+0.038) | 1.185× (−0.004) | 1.186× (−0.003) | 1.173× (−0.016) |
| `v331` | 1.190× | 1.222× (+0.032) | 1.179× (−0.011) | 1.180× (−0.010) | 1.166× (−0.024) |
| `s221` | 2.011× | 2.133× (+0.123) | 2.069× (+0.059) | 2.066× (+0.055) | 2.045× (+0.034) |
| `s331` | 1.912× | 2.006× (+0.094) | 1.942× (+0.030) | 1.940× (+0.028) | 1.919× (+0.007) |
| Mean error; largest | | 0.063×; 0.123× | 0.039×; 0.066× | 0.040×; 0.075× | 0.020×; 0.034× |

- **Taking the M3 Max's speedup as the Mac mini's** overestimates every case, by 0.063× on average.
- **The host ratio predicts without bias,** within 0.04× on average (mean signed error −0.002×), and 0.07× at most. Splitting it by phase does not help on its own, because the ratio for T's forces mixes the two groups. It overestimates the larger cells and underestimates `b12` and `c14`.
- **Within each size group, per phase, the error is 0.02× on average.** The groups were drawn after seeing the phase table above, and the small group has two cases, so this row is a fit, not a test.
- **`s331`'s was the one prediction made before its result.** By 1 Dec 2026, during its 1-A run, the other cases' host ratios gave about 111,500 s (A), 57,200 s (T) and 1.95×. It was stated to the user then, but not recorded here. A came in 0.3% under it, T 1.6% over it, and the speedup 0.04× under it.

**Energy.** T's extra power over A does not carry from one host to the other:

| Case | T's power over A's, M3 Max | T's power over A's, Mac mini |
| --- | --- | --- |
| `C-b12k884` | +33% | +6.8% |
| `s331` HSE06 | +28% | +6.5% |
| `C-v331` | +2.5% | −1.6% |

- **On the Mac mini, T draws 0.5–7.8% more than A on `vasp_std`'s HSE06** (`b12`, `c14`, `g331s`, `s221` adjusted, `C-b12k884`), and 1.6–8.2% less on `vasp_gam`'s (`g331g`, `v331`, `C-v331`).
- **Given its time gain of 1.91×, the `vasp_std` range puts `s331`'s HSE06 energy gain at 1.77–1.90×. It is 1.80×.** Energy can be predicted from the same host's runs, not from the other host's.

## 3. v0.9c: calibration (#38), and U against T

### Step 2: the MacBook check
Run on the MacBook from 2 Dec 2026, 23:56 UTC, to 3 Dec, 03:41 UTC, in one detached session (`tools/stepK09.zsh` in the MacBook's v0.9 workspace; results in `~/vasp-runs/v0.9` there).

**The sweep on the M3 Max** (`calib38-m3`): `scripts/vmb_calibrate.py` with the Mac mini's plan (the same shapes and weights), 8 processes; every round started quiet. Its table (`350c12b8…`) beside T's choices, with the class ratios (OpenBLAS's time over Accelerate's, warm and cold; the gate is 1.1× in both):

| Choice | Ratios | The M3 Max's table | T |
| --- | --- | --- | --- |
| DGEMV, strided | 9.42, 9.24 | Accelerate | Accelerate |
| DGEMV, unit stride | 0.64, 0.79 (the smallest bucket, up to 32 KiB) | OpenBLAS at every size | Accelerate up to 1 MiB |
| DGEMM | 0.91, 0.91 | OpenBLAS | Accelerate |
| ZGEMM | 1.17, 1.23 at T's rule, with at least one shape slower on Accelerate | off: no rule passes | n≥24, m≥32, k≥56 |

**U with the M3 Max's choices (U-M3) against T.** U's library (`0b4ddc7`) with that table, `select-m3max-v1.txt` and mode `kernel`, relinked as `vasp_std` (manifest `v09m3`), against T (`v08d1`): `b12` PBE, then HSE06 fixed work from `W-b12`, A B B A A B, n = 3 (A is T; labels `Kc-b12-<pbe|hse>-<i>-<A|B>`).

| `b12` | T | U-M3 | U-M3 over T | Pairs (1/2, 4/3, 5/6) |
| --- | --- | --- | --- | --- |
| PBE | 18.51 ± 0.04 s | 19.18 ± 0.02 s | 1.036 | 1.034, 1.038, 1.036 |
| HSE06 | 1,854.30 ± 2.55 s | 2,041.60 ± 6.96 s | 1.101 | 1.100, 1.098, 1.106 |

- **The gate fails in every pair:** U-M3 is 3.4–3.8% slower than T on PBE and 9.8–10.6% slower on HSE06. #38's M3 Max check is not met.
- **Every pair is `CPU A/B consistent`,** with identical energies and forces and all six observables equal (`check-K.txt`).
- **T's HSE06 times match v0.8e's** on the same machine (1,854–1,867 s).

### Why the sweep chose differently: the process count (post hoc)
Run on 3 Dec 2026, from 14:46 to 15:51 UTC, after the gate failed, on the user's request (`tools/procs09.zsh`; `calib38-m3-p1`, `calib38-m3-p8b`). The hypothesis: 8 processes calling BLAS at the same moment slow Accelerate, while VASP's ranks rarely call it at once. The tool ran unchanged, on the same plan and shapes, at 1 process and then at 8 again. No round started busy.

| Class | 2 Dec, 8 processes | 3 Dec, 1 process | 3 Dec, 8 processes |
| --- | --- | --- | --- |
| DGEMV, strided | 9.42, 9.24 | 7.48, 9.93 | 10.12, 9.08 |
| DGEMV, unit stride, up to 32 KiB | 0.64, 0.79 | 1.09, 1.27 | 0.59, 0.63 |
| DGEMM | 0.91, 0.91 | **3.75, 4.01** | 0.96, 0.88 |
| ZGEMM at T's rule | 1.17, 1.23 | **5.40, 5.53** | 1.13, 1.47 |

- **At 1 process the table moves toward T's:** DGEMM on Accelerate, and ZGEMM at n≥48, m≥128, k≥56. Unit-stride DGEMV stays on OpenBLAS, because its smallest bucket is 1.09× warm, under the 1.1× gate.
- **At 8 processes the table repeats 2 Dec's exactly.**
- **The slowdown is Accelerate's.** From 1 process to 8, each class's weighted time per call rises:
  - Accelerate: 4.3–5.3× on DGEMM and unit-stride DGEMV, 2.0× on ZGEMM, and 1.1× on strided DGEMV;
  - OpenBLAS: 1.1–1.4×, except cold unit-stride DGEMV at 2.2×.
- **So the sweep tests a worst case.** It keeps every process in BLAS at once, and VASP's ranks are not. T's rules were each kept by paired VASP runs, so they reflect VASP's own overlap. #38 cited the same effect for DGEMV from v0.5: Accelerate's gain fell from 8.3× with 1 process to 1.7–2.9× with 8.
- **The Mac mini's 8-process sweep still favoured Accelerate** (DGEMM 1.14, 1.37; ZGEMM 1.35, 1.50 at T's rule). It was not run there at 1 process.
- **Not known:** which shared hardware the 8 processes wait on (the M3 Max's layout was not checked), and how often VASP's ranks are in BLAS together.

### Step 4: U against T on the Mac mini (W7)
Window W7 ran from 2 Dec 2026, 16:25 UTC, to 3 Dec, 17:51 UTC (25.4 h), as one detached chain with no deadline (`tools/window09.zsh W7 U4`). All 54 runs finished. `LOOP+` is in seconds, mean ± SD of three runs per build. T/U is mean T over mean U, so above 1 U is faster, with the pair ratios (1/2, 4/3, 5/6) as its spread. The last column is §1's upper bound: the share of T's time on calls U handles differently. Extracts: `docs/data/v0.9c-runs.tsv` and `v0.9c-summary.tsv`, with the outputs in `docs/data/outputs/v0.9c`.

| System | Functional | T | U | T/U | Pairs | Whole job | U differs on (§1) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `g331g` | PBE | 291.9 ± 0.5 | 293.7 ± 1.8 | **0.994** | 1.001, 0.995, 0.986 | 0.994 | about 10% |
| `g331g` | HSE06 | 562.6 ± 1.7 | 559.5 ± 2.5 | **1.006** | 0.998, 1.012, 1.007 | 1.005 | about 39% |
| `v331` | PBE | 322.1 ± 3.7 | 321.9 ± 0.3 | **1.001** | 1.013, 0.993, 0.995 | 1.001 | about 10% |
| `v331` | HSE06 | 554.1 ± 2.4 | 552.2 ± 1.4 | **1.003** | 0.999, 1.002, 1.009 | 1.003 | about 39% |
| `c14` | PBE | 20.24 ± 1.09 | 21.33 ± 0.40 | **0.949** | 0.988, 0.920, 0.937 | 0.946 | about 40% |
| `c14` | HSE06 | 999.1 ± 1.5 | 998.1 ± 1.1 | **1.001** | 1.001, 1.002, 1.000 | 1.001 | about 0.2% |
| `b12` | PBE | 16.59 ± 0.19 | 17.28 ± 0.05 | **0.960** | 0.970, 0.955, 0.955 | 0.963 | about 8% |
| `b12` | HSE06 | 1,692.5 ± 0.7 | 1,693.4 ± 0.7 | **0.999** | 1.000, 1.000, 0.999 | 0.999 | about 0.01% |
| `s221` | HSE06 | 10,763.4 ± 3.7 | 10,757.1 ± 17.2 | **1.001** | 1.002, 1.001, 0.999 | 1.001 | about 41% |

- **On HSE06, U is level with T:** T/U 0.999–1.006, pairs 0.998–1.012. That holds where U's choices touch about 40% of T's time (`g331g`, `v331`, `s221`) as much as on the near-controls.
- **The near-controls,** `c14` and `b12` HSE06, are at 1.001 and 0.999. U's library costs no time where its choices change almost nothing.
- **On PBE, U is slower on `b12` and `c14`:** it takes 4.2% longer on `b12` (every pair 0.955–0.970) and 5.4% longer on `c14` (0.920–0.988).
  - On `b12` the one class U handles differently is unit-stride DGEMV from 512 KiB to 1 MiB, about 8% of T's time. T sends those calls to Accelerate; U sends them to OpenBLAS, because the sweep's 1 MiB bucket passed warm (4.88×) but not cold (1.01×, §1). VASP's runs show that Accelerate pays there on the Mac mini, as T's rule has it.
  - On `c14` U's FFT plans differ too, but on `c14`'s grid they take 0.89–0.91 of T's plans' time on the Mac mini, in the replay below. So the loss points to the DGEMV rule here as well. It was not profiled.
- **`g331g` and `v331` PBE** are at 0.994 and 1.001, pairs 0.986–1.013.
- **The upper bounds are far from what U changes:** about 39% of T's time on `g331g` and `v331` HSE06 is in calls U handles differently, and U is 0.3–0.6% faster there.
- **T ran 0.5–3.5% slower in W7 than in v0.9b,** on the same host with the same executables. The largest gap is `b12` HSE06, at 1,692.5 s against 1,635.7 s. T and U alternate within each pair, so T/U is not affected. The cause wasn't found. macOS's indexing services (`mds_stores`, `mediaanalysisd`, `corespotlightd`, `fileproviderd`) were at 30% of a core or more in 34 of the 54 snapshots taken before a run, against 34 of 80 in v0.9b.

**Correctness.**
- **Every pair agrees.** All 27 pairs are `CPU A/B consistent` (`scripts/compare_runs.py`, with `--fixed-work` for HSE06), and every observable agrees (`docs/data/v0.9c-observables.tsv`). The largest |dTOTEN|/N is 1.7e-9 eV/atom (`b12` HSE06), and the largest |dF| is 1e-6 eV/Å (`g331g` HSE06).
- **The check needs `compare_runs.py` from `0b4ddc7` or later.** Earlier versions don't read U's routing-table declaration, and they call its evidence invalid.
- **The energies are v0.9b's.** In each case, W7's first T run and first U run end within 1e-8 eV per cell of v0.9b's T run (`Se-…-2-B`), for example at −529.05410050 eV for `s221` HSE06, all three of them.
- **Every run passed step U4's checks (§1).** Each had COMPLETE evidence. Each U run declared its routing table, the selection `a550ec64…` with no fallback, and mode `kernel-strided`.

**Energy,** measured as in §2. The T/U energy is mean T energy over mean U energy, with the pair ratios as its spread. Above the 2.07 W idle baseline, every ratio is within 0.003 of the whole-machine figure.

| System | Functional | T: W, Wh per run | U: W, Wh per run | T/U energy | Pairs | T/U time |
| --- | --- | --- | --- | --- | --- | --- |
| `g331g` | PBE | 61.6, 5.07 | 66.6, 5.51 | **0.919** | 0.813, 0.982, 0.961 | 0.994 |
| `g331g` | HSE06 | 62.0, 9.77 | 60.2, 9.44 | **1.035** | 1.044, 1.034, 1.026 | 1.006 |
| `v331` | PBE | 66.3, 6.01 | 65.6, 5.94 | **1.012** | 1.065, 0.965, 1.007 | 1.001 |
| `v331` | HSE06 | 61.9, 9.60 | 60.3, 9.33 | **1.029** | 1.033, 1.025, 1.030 | 1.003 |
| `c14` | HSE06 | 66.2, 18.40 | 66.2, 18.40 | **1.000** | 1.003, 1.001, 0.997 | 1.001 |
| `b12` | HSE06 | 67.7, 31.84 | 67.7, 31.90 | **0.998** | 0.998, 0.999, 0.998 | 0.999 |
| `s221` | HSE06 | 63.5, 189.82 | 63.7, 190.49 | **0.996** | 1.001, 0.997, 0.991 | 1.001 |

- **Not covered:** `b12` and `c14` PBE (17–21 s runs).
- **On `vasp_gam` HSE06, U uses about 3% less energy than T,** at 1.035 (`g331g`) and 1.029 (`v331`), with every pair between 1.025 and 1.044. It is only 0.3–0.6% faster, but draws 2.5–2.8% less power: 60.2 W against 62.0 W, and 60.3 W against 61.9 W.
  - U differs from T in two ways in these runs: the fast path's mode (U leaves unit-stride tiny calls to Accelerate) and the FFT plans.
  - Which of the two lowers the power was not measured.
- **The PBE figures of `g331g` and `v331` are rough,** with 5–6 accumulator updates per run. `g331g`'s pair 1/2, at 0.813, comes from W7's first run drawing 53.9 W against 65–67 W for the runs after it, as at the start of v0.9b's windows (§2).
- **Elsewhere the energy follows the time.**

### The FFT wisdom replay, on both hosts (not a gate)
`tools/wisrep09.zsh`, with no VASP: the selected library (NEON FFTW) on the six selected problems, with PATIENT plans from T's wisdom (planned on the M3 Max) and from U's (planned on the Mac mini).
- **The setup:** 8 processes at once, warm (W64) and cold (C64), with medians over 8 replicas × 3 rounds.
- **When it ran:** on the M3 Max on 3 Dec 2026 at 03:40 UTC, after step 2, and on the Mac mini at 17:53 UTC, after W7.
- **Its inputs:** both hosts used the same three input files, and every plan came from its wisdom file. The extract is `docs/data/v0.9c-fft-replays.tsv`.

U's plans' time per call over T's, warm / cold (below 1, U's plans are faster):

| Problem | Grid | M3 Max | Mac mini |
| --- | --- | --- | --- |
| `s221` exchange, `dft_3d` | 48×48×60 | 0.999 / 1.035 | 1.015 / 0.985 |
| `c14` orbitals, `dft_3d` | 48×48×48 | 0.955 / 0.927 | 0.885 / 0.905 |
| `g331g` orbitals, `dft_r2c_3d` | 90×90×80 | 1.060 / 1.062 | 1.026 / 1.010 |
| `g331g` orbitals, `dft_c2r_3d` | 90×90×80 | 1.087 / 1.098 | 1.071 / 1.065 |
| `g331g` exchange, `dft_r2c_3d` | 70×70×60 | 0.973 / 0.992 | 0.952 / 0.976 |
| `g331g` exchange, `dft_c2r_3d` | 70×70×60 | 1.000 / 1.033 | 0.954 / 0.987 |

- **Planning on the Mac mini doesn't make every plan faster there.** On both hosts, U's plans are faster on `c14`'s grid (0.89–0.91 on the Mac mini) and slower on `g331g`'s orbital grid (1.01–1.07 on the Mac mini), where T's plans, made on the M3 Max, win on the Mac mini too. Elsewhere the two differ by 5% or less.
- **This fits W7.** U is 0.3–0.6% faster on `g331g` and `v331` HSE06, where slower orbital plans meet faster exchange plans, and 0.1% on `s221`. Re-planning the wisdom per host, like re-deriving the routing table, gains nothing measurable on these cases.

### Step 5: the phase model (#81), post hoc
Computed on 3 Dec 2026 by the rules fixed in §1 (committed before this computation), from the runs' `OUTCAR`s and whole-job times: on the M3 Max, `docs/data/v0.8g-converged.tsv` and `docs/data/outputs/v0.8e`; on the Mac mini, v0.9b's runs. Each figure is T over A. The error is S_obs / S − 1, positive when the converged run gained more than the figure says.

| Host | Case | w_steps | s_steps | s_after | S_pred | S_obs | Error | Naive (s_steps) | Error | Fixed work (`LOOP+`) | Error |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| M3 Max | `b12` | 0.878 | 2.454× | 3.437× | 2.543× | 2.585× | **+1.6%** | 2.454× | +5.3% | 2.822× | −8.4% |
| M3 Max | `v331` | 0.940 | 1.219× | 1.227× | 1.220× | 1.226× | **+0.5%** | 1.219× | +0.5% | 1.222× | +0.3% |
| Mac mini | `b12` | 0.880 | 2.408× | 3.408× | 2.496× | 2.499× | **+0.1%** | 2.408× | +3.8% | 2.781× | −10.1% |
| Mac mini | `v331` | 0.940 | 1.233× | 1.114× | 1.225× | 1.216× | **−0.7%** | 1.233× | −1.3% | 1.190× | +2.2% |

- **The model is within 1.6% on all four cases** (0.7% on average). The naive estimate errs by up to 5.3%, and the fixed work's own speedup by up to 10.1%.
- **On `b12`, fixed work overstates the converged gain by 8–10%,** because the forces, which gain 3.4×, take 46% of A's fixed work but 12% of its converged run. Weighting the phases by the converged run removes that.
- **On `v331` the two phases gain alike,** so every figure is close, on both hosts. The Mac mini's smaller gain after the steps (1.11×, §2) carries over to its converged run.
- **The largest error, `b12` on the M3 Max,** matches a difference in the step speedup: 2.50× in the converged runs (8×8×4) against 2.45× in the fixed work (6×6×4). On the Mac mini the two are 2.42× and 2.41×. This explains the error after the fact; it is not part of the model.
- **Startup and teardown,** outside `LOOP+`, are 0.005% of A's converged `b12` and 0.12% of `v331`, so the rule folding them into the steps changes nothing here.
- **What the model needs:** A's converged run, for the weights. It predicts T's converged speedup without a converged T run, but not without any converged run.
- **All of this is post hoc.** Both hosts' converged results were known before the model was written down. The prospective test is v0.10b's.

## 4. Summary: what carries over to the M5 Pro
v0.9 repeated v0.8's measurements on a second, dedicated host, a Mac mini with an M5 Pro, with T built from the same objects and every choice in it made on the M3 Max (v0.9b, §2). It then derived each per-machine choice again on the Mac mini, as U, and measured U against T (v0.9c, §3). The data behind every figure, with the `OUTCAR` and `OSZICAR` of each run, are in `docs/data` (`v0.9b-*`, `v0.9c-*`, `v0.9-power*`).

### 4.1 What carries over
- **T's gains, with no choice made again.** Converged HSE06 runs reach their solution 2.50× (`b12` at 8×8×4) and 1.22× (`v331`) faster than the OpenBLAS start on the Mac mini, against 2.58× and 1.23× on the M3 Max. They take the same SCF steps to the same energies, for 2.34× and 1.24× less energy. HSE06 fixed work is 1.19–2.78× faster and the PBE single point 1.05–1.56×.
- **Agreement.** All 79 timed pairs on both hosts are `CPU A/B consistent`, with every observable equal: 46 in v0.9b, 27 in W7 and step 2's 6. Each final energy matches the M3 Max's runs of the same case to within 2e-8 eV/atom.
- **The SCF steps' gain.** It is the same on both hosts within 0.04× (§2, "Predicting the Mac mini from the M3 Max").
- **The phase model (#81).** Weighted by A's converged run, the fixed work's phase speedups give each converged speedup within 1.6% on both hosts (§3). This is post hoc; the prospective test is v0.10b's (#83).
- **The energy follows the time** on the Mac mini, case by case.

### 4.2 What does not, and why
- **The size of the gain.** PBE gains 0.03–0.17× more on the Mac mini, and HSE06 0.01–0.12× less (§2).
  - The HSE06 gap is in the forces of the cells of 48 atoms or more. There, T's forces take 0.97–0.98 of the M3 Max's time, against 0.86–0.91 for every other phase. So they gain 0.11–0.29× less.
  - Why was not found: no profile of T's forces was run on both hosts.
- **T's extra power over A.** On the M3 Max, T draws 28–33% more than A on `C-b12k884` and `s331`'s HSE06. On the Mac mini it draws 0.5–7.8% more on `vasp_std`'s HSE06, and less on `vasp_gam`'s. So the energy gain stays closer to the time gain on the Mac mini, and energy is predicted from the same host's runs, not the other host's.
- **The M3 Max's speedup as a forecast.** Taken as the Mac mini's, it overestimates every case, by 0.063× on average. The host ratio of the other cases predicts within 0.04× on average and 0.07× at most (§2).

### 4.3 Per-machine calibration isn't needed (#38)
- **On the Mac mini, U gains nothing over T.** U is T's code with the Mac mini's own routing table, FFT selection and wisdom, and fast-path mode.
  - It is level with T on HSE06: T/U 0.999–1.006.
  - It is 4–5% slower on `b12` and `c14` PBE, where its DGEMV rule sends calls from 512 KiB to 1 MiB to OpenBLAS.
- **On the M3 Max, the tool doesn't reproduce T's choices.** Its own table was 3.6% slower than T on `b12` PBE and 10.1% slower on HSE06.
- **Why the tool misleads:** its replays keep 8 processes in BLAS at once, which makes Accelerate's DGEMM and unit-stride DGEMV calls 4.3–5.3× slower than with 1 process, against 1.1–1.4× for OpenBLAS. At 1 process its table moves toward T's.
- **FFT plans made on the Mac mini are not uniformly faster there.** T's, made on the M3 Max, win on `g331g`'s largest grid on both hosts.
- **So T's rules stay the built-in defaults on every host** (the user's decision of 3 Dec 2026, §1). The routing-table loader stays, so a table can still override them.

### 4.4 Limits
- **Two hosts, both Apple Silicon:** one M3 Max and one M5 Pro, with the same toolchain and VASP 6.6.1, on v0.8's series of TiO2 and Co3O4.
- **The phase model and the host-ratio prediction are fits after the fact,** apart from `s331`'s prediction, which was stated before its result but not recorded here.
- **The power figures** are the DC input on both hosts, not wall power.
- **Not explained:** why T's forces on the larger cells barely gain from the M5 Pro, and which of U's two differences lowers its power on `vasp_gam` HSE06.

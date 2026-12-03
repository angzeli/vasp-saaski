# v0.10 results: a strong baseline and a prospective prediction

**Status: v0.10a's plan and setup (§1) were written on 3 Dec 2026, before any of its runs. The MacBook's part of a0 is done: the six candidates are built for both executables (§1). Nothing has run on the Mac mini.** v0.10b's plan (#83) goes into §1 before any of its runs. Tracking: #82 (v0.10a), #83 (v0.10b).

Every comparison up to v0.9 is against A, the v0.5 OpenBLAS start: what a user gains by installing SAASKI over the package defaults. v0.10a asks how much of that gain needs SAASKI itself (per-call routing, plan reuse, the small DGEMV kernel), rather than just linking the best fixed libraries. Its comparator is F, VASP linked against the best fixed BLAS/LAPACK and FFT combination tested, with no per-call routing.

| Stage | Purpose | Tracking |
| --- | --- | --- |
| v0.10a | F, the best fixed-library build, against S | #82 |
| v0.10b | A held-out converged HSE06 speedup, predicted before its accelerated run | #83 |

## 1. Plan and setup

### v0.10a: decisions
- **S = T** (#82's rule: F against U, or T if v0.9 found no difference). v0.9 found U level with T on HSE06 and slower on two PBE cases (RESULTS-v0.9 §4), so S is T: `v09-t` and `v09g-t` on the Mac mini, `v08d1` on the MacBook.
- **F is chosen per executable:** F_std for `vasp_std`, F_gam for `vasp_gam` (the user, 30 Nov 2026).
- **`s221` is left out** of a2, and `C-v331` is in a3 (the user, 30 Nov 2026).
- **Agreed by the user on 3 Dec 2026, before any run:**
  - the `vasp_gam` candidates' agreement check is `g331g` PBE (`b12` is k-point sampled and can't run on `vasp_gam`);
  - each candidate's check run is sampled, to show which libraries serve VASP's calls (below);
  - the crash rule (below).
- **Run settings:** v0.9's, unchanged (RESULTS-v0.9 §1), with the same inputs and restart files.

### The candidates
Six builds, {OpenBLAS, Accelerate} × {Homebrew FFTW, NEON FFTW, ArmPL}, each for `vasp_std` and `vasp_gam`. Each library serves every call of its role: per-routine splits are routing, and aren't candidates.

| Candidate | BLAS and LAPACK | FFT |
| --- | --- | --- |
| `ob-brew` | OpenBLAS 0.3.34 (`aeb5f40d…`) | Homebrew FFTW 3.3.11 (`2eda1ef2…`) |
| `ob-neon` | OpenBLAS | the NEON FFTW 3.3.11 (`9e5c7058…`), T's selected library |
| `ob-armpl` | OpenBLAS | ArmPL 26.07 (`2af76452…`) through `armpl-fftw-shim` (`0837f0b6…`) |
| `ac-brew` | Accelerate, with `accelerate-shim.c` | Homebrew FFTW |
| `ac-neon` | Accelerate | the NEON FFTW |
| `ac-armpl` | Accelerate | ArmPL through the shim |

- **How they're built** (`tools/prep10f.zsh` in the v0.10 workspace): `scripts/relink-vasp.sh --direct-openblas` (new in v0.10a) or `--direct-accelerate` (v0.6), with `--fftw-prefix` for the NEON FFTW and the ArmPL shim. Same objects, compiler, Open MPI and ScaLAPACK as A and T, and no libvmb: no executable has a libvmb symbol.
- **Accelerate:**
  - Loaded first, so that Open MPI's flat namespace binds VASP's BLAS calls to it (v0.6).
  - `accelerate-shim.c` replaces `zdotc_` and `cdotc_`, whose result Accelerate returns the f2c way. They are the only such functions VASP's objects call (9 `zdotc_` and 1 `cdotc_` references in `build/std`).
- **ArmPL** goes through v0.7's shim, which loads ArmPL privately and only forwards FFTW's entry points, so ArmPL's own BLAS can't bind. Every FFTW symbol the executables import is defined by the library each one loads (`nm`).
- **ScaLAPACK is the same in every build, A and T included.** Homebrew's ScaLAPACK binds its own BLAS and LAPACK calls to OpenBLAS directly, whatever VASP links. This corrects #82's plan of 30 Nov 2026, which had ScaLAPACK's BLAS going to the candidate's BLAS. F's libraries are those VASP's own code calls.
- **What F doesn't have:** no shape rules, no fast path, no plan cache and no wisdom file. Each library plans and runs as VASP asks it to.
- **Where:** built on the MacBook (3 Dec 2026), and copied byte for byte to the Mac mini, as v0.9 copied T.
- **Manifests:** `v10-<candidate>` and `v10g-<candidate>` on each host, with the backend fields nominal (no libvmb is linked), as v0.6's direct build.

### Stages and hosts

| Job | Host | What | Runs | Estimate |
| --- | --- | --- | --- | --- |
| M0, M1 | MacBook | The tools and the twelve builds | — | done |
| N0 | Mac mini | Copy the executables, write their manifests, check every library's digest | — | 15 min |
| N1 (a0) | Mac mini | The checks below, untimed | 12 | 1 h |
| N2 (a1) | Mac mini | The selection | 26 | 10 h (9–12) |
| — | Mac mini | v0.10b (#83), b1–b5 | | 15–24 h |
| N3 (a2) | Mac mini | The drift run, then the series | 61 | 12 h (11.5–16.5) |
| N4 (a3) | Mac mini | `C-v331` | 6 | 5.3 h (5.1–5.6) |
| N5 (a3) | Mac mini | `C-b12k884` | 6 | 33 h (31–54) |
| M2 (a5) | MacBook | F_std against T, `b12` HSE06, after a1 | 7 | 3.3 h (3.1–5.9) |
| M3 (a4) | MacBook | The report | — | after a3 |

- **The estimates** use v0.9's measured times on the Mac mini, with T 2% slower (W7). F lies between T and A: about 0.85–1.0× A's time for the OpenBLAS candidates, and about 1.15× T for an Accelerate one. The upper ends are F as slow as A. Gaps between runs add nothing measurable (W7: 25.41 h of runs in a 25.4 h window).
- **The order on the Mac mini:** a0 → a1 → #83's runs and prediction → a2 → a3, each a detached chain, nothing else running on the host. a5 runs on the MacBook in any idle stretch after a1.

### a0: the checks (untimed, the Mac mini)
A candidate that fails any of these is excluded, with the reason recorded.
- **#41's guard** (`make test-zgemm-guard`), for the Accelerate candidates. The Mac mini's macOS (27.2, 26B123) and Accelerate are unchanged since v0.9's full pass.
- **The FFT replay** of the series' 16 complex grids, for the three FFT libraries.
- **One check run per executable** (`chain10.zsh X-<candidate>`): `b12` PBE on `vasp_std` and `g331g` PBE on `vasp_gam`. Each must:
  - complete, with no backend (evidence `INCOMPLETE`, no rank report);
  - pass the library check: `sample` of one rank shows VASP's BLAS and LAPACK calls running only in the candidate's BLAS and its FFTW calls only in libfftw3, and `lsof` shows that libfftw3 mapped from the candidate's FFT library (`tools/libcheck10.py`);
  - be `CPU A/B consistent` with v0.9b's archived A run (`compare_runs.py`, F as the run without a backend).

### a1: the selection (the Mac mini)
- **Runs:** HSE06 fixed work, one run per candidate, on `b12` and `g331s` (`vasp_std`) and `g331g` (`vasp_gam`). `b12` runs in the candidates' order and `g331s` in reverse, so that drift doesn't favour one end of the list.
- **Ranking:** per executable, by the geometric mean of `LOOP+` over its cases.
- **The pair:** the top two get one A B B A pair, the first-ranked as A, on the case where their two selection runs sum lowest.
- **F is the faster in the pair,** unless the two pair means are within 2%. Then the simpler build wins: the earlier in the order `ob-brew`, `ob-neon`, `ob-armpl`, `ac-brew`, `ac-neon`, `ac-armpl` (OpenBLAS over Accelerate, then Homebrew FFTW, NEON FFTW, ArmPL). The order is fixed here, before any run.
- **F is then frozen** in the workspace's `f-frozen.txt`, with every candidate's figure. a2, a3 and a5 use it unchanged.
- **The overlap with the evaluation cases** (`b12`, `g331s` and `g331g` are in a2) favours F, which is the conservative direction. The report says so.

### The crash rule
An F that sends every ZGEMM to Accelerate runs for hours in a3, and #41's crash came after 2 h 22 min in a long run.
- **A run that doesn't complete** (a signal, a timeout or a refused launch) is rerun once, as `<label>-r`, at the end of its step.
- **A second failure** is recorded and not retried:
  - in a1, it excludes that candidate;
  - after F is frozen, it is reported as F failing that case, and F is not changed.
- **A failed check** (a declaration, the evidence, the libraries) stops its step instead: it means a wrong build or tool, not a library fault.

### a2: the series (the Mac mini)
- **The drift run first:** one A `b12` HSE06 run, which must be within 2% of v0.9b's A mean (4,548.5 s), or be reported. W7 found T 0.5–3.5% slower than in v0.9b.
- **F against T,** A B B A A B (A = F, B = T), n = 3, PBE single point and HSE06 fixed work, on `b12`, `c14`, `g331s` (`vasp_std`) and `g331g`, `v331` (`vasp_gam`).
- **T's checks are v0.9's:** its declaration, the FFT selection's serving rule and the fast path on HSE06.

### a3: the converged runs (the Mac mini)
`C-v331` (F_gam) and `C-b12k884` (F_std) against T, A B B A A B, n = 3, whole job, from v0.9's donors. Each run must reach EDIFF.

### a5: the MacBook check
F_std against T (`v08d1`) on the M3 Max, `b12` HSE06 fixed work, A B B A A B, n = 3, using the F_std frozen on the Mac mini. It starts with one untimed check run of F_std on this host, with the library check and agreement with v0.8e's A. The MacBook's macOS is 27.2 (26B5091g), a different build from the Mac mini's, so its Accelerate may differ.

### Agreement
Every pair must be `CPU A/B consistent`, with observables within 1 meV and 0.001 μB, as in v0.9.

### a4: the report
- **Per case:** A→F, F→S and A→S, with the three pair ratios as the spread.
- **A→F = (A→S from v0.9) ÷ (F→S),** labelled as combined across stages.
- **The share of the gain that needs SAASKI itself:** ln(F→S) / ln(A→S).
- **Every case where F ties or beats S** is reported as it is, and so is every exclusion and its reason.

### Timeouts and tools
- **Timeouts** (`tools/timeouts10.txt`): v0.9's, about 3× the slower host's A run. One file serves both hosts.
- **The workspace:** `~/Desktop/vasp-metal-gpu-v0.10` on the MacBook and `~/vasp-metal-gpu-v0.10` on the Mac mini, with one host file each (`hosts/macbook.env`, `hosts/mini.env`). Run outputs go to `~/vasp-runs/v0.10` on each host, with v0.9's restart files linked in.
- **The tools:**
  - `tools/prep10f.zsh` builds the candidates;
  - `tools/chain10.zsh` runs every step: `X-<candidate>`, `SEL`, `DRIFT`, `S-<sys>`, `C-<sys>` and `M-b12`;
  - `tools/libcheck10.py` is the library check;
  - `tools/launch.sh` is v0.9's launcher, unchanged.

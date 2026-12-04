# v0.10 results: a strong baseline and a prospective prediction

**Status: v0.10a's plan and setup (§1) were written on 3 Dec 2026, before any of its runs. a0 and a1 are done (§2): all six candidates passed the checks, and the selection chose `ac-neon` (Accelerate with the NEON FFTW) for both executables. v0.10b's plan (#83) was written into §1 on 4 Dec 2026, before any of its runs, and its sizing step chose `gan16-k445` the same day (§3). a5, the MacBook check, ran on 4 Dec 2026 (§4): T is 1.48× faster than F_std on `b12` HSE06 fixed work.** Tracking: #82 (v0.10a), #83 (v0.10b).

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
- **Manifests:** `v10-<candidate>` and `v10g-<candidate>` on each host, with the backend fields nominal (no libvmb is linked), as v0.6's direct build. They pin the aggregator at `340db50` (`7f30c238…`). The first set, written on 3 Dec 2026, pinned a wrong copy of it and was replaced before any run.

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
  - pass the library check: `sample` of one rank shows VASP's BLAS and LAPACK calls running only in the candidate's BLAS and its FFTW calls only in the candidate's FFT library, and `lsof` shows that libfftw3 mapped from the candidate's FFT library (`tools/libcheck10.py`);
    - **Corrected on 4 Dec 2026, after the first `armpl` check run and before any timed run.** The first rule accepted VASP's FFTW calls only in a `libfftw3` image. The shim's entry points are tail jumps into ArmPL, so ArmPL's own frame is the one VASP calls, and both `armpl` candidates failed on that alone. Every saved sample was judged again with the corrected tool, and both `armpl` checks were rerun. The first runs are kept in `superseded/`.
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
  - `tools/launch.sh` is v0.9's launcher, with one line added for v0.10b (below).

### v0.10b: the held-out prediction (#83)
Written on 4 Dec 2026, before any GaN run. #83's plan, agreed on 30 Nov 2026, holds; this records the choices it left open.
- **The test:** #81's phase model predicts S's converged HSE06 speedup over A on a workload outside the suite. It uses A's converged runs and both builds' fixed work, before any converged run on S.
- **The builds:** A is v0.9's A (`v09-off`) and S is T (`v09-t`). U made no difference on HSE06 (v0.9 §3), so v0.9 left T. Nothing is tuned for GaN.
- **The model:** #81's, unchanged (RESULTS-v0.9 §1), computed as v0.9 computed its figures:
  - w comes from A's converged runs, with the time outside `LOOP+` folded into the steps;
  - s comes from the fixed work, where the steps are the sum of the `LOOP:` lines.

  `tools/phase10b.py` reproduces v0.9's Mac mini `b12` row from the archived runs: w_steps 0.880, s_steps 2.408, s_after 3.408, S_pred 2.496, S_obs 2.499.

### b0: the workload
- **Wurtzite GaN,** the user's choice: no oxygen, no transition metal, non-magnetic, gapped, k-point sampled, run on `vasp_std`.
- **The structure:** from Paszkowicz, Podsiadło and Minikayev, *J. Alloys Compd.* 382, 100–106 (2004), doi:10.1016/j.jallcom.2004.05.036.
  - **Parameters,** from the article's Table 4: a = 3.18940(1) Å, c = 5.18614(2) Å, u = 0.3789(5). They come from powder X-ray diffraction at 298 K, refined with the pseudo-Voigt profile, the authors' better fit (Rwp 9.70, against 11.42 for Pearson VII). Ga is at (1/3, 2/3, 0) and N at (1/3, 2/3, u), as in the article.
  - **Not relaxed further,** like v0.4's Co3O4 (a = 8.065 Å, u = 0.388).
  - **A cross-check:** Leszczynski et al., *J. Appl. Phys.* 76, 4909 (1994), give a = 3.1880 Å and c = 5.18561 Å for bulk GaN at 294 K, within 0.04%.
  - **The abstract's misprint:** the article's abstract gives a as 3.28940(1) Å. Its Table 4, its text and its conclusions all give 3.18940(1) Å, which matches its c/a of 1.62606. Checked against the article on 4 Dec 2026.
- **The inputs follow v0.8's conventions.** `tools/build_inputs10b.py` imports v0.8's `build_inputs08.py` (`43692ec2…`) unchanged for its settings and roles, so these match by construction:
  - **The common settings:** PBE, ENCUT 600, PREC Accurate, LREAL .FALSE., LASPH, LMAXMIX 4, ALGO Normal, EDIFF 1e-6, ISMEAR 0, SIGMA 0.05;
  - **The HSE06 keys:** HFSCREEN 0.2, AEXX 0.25, PRECFOCK Normal, LFOCKACE;
  - **The roles and meshes:** `pbe-wave`, `pbe-sp`, `hse-probe`, `hse-fw`, `hse-conv`, with Γ-centred meshes.

  An `hse-fw` INCAR differs from `b12`'s only in NBANDS and the grids `b12` sets for TiO2's folding.
  - **Potentials:** PAW_PBE Ga_d and N, VASP's recommended ones, from the same potpaw_PBE set as Ti_pv, Co and O.
  - **Spin, symmetry and grids:** ISPIN 1, symmetry on, and VASP's own FFT grids, as `c14`.
  - **NBANDS:** VASP's own default for these runs, written out as `b12`'s 56 and `c14`'s 64 are. A short run without it gave 24 and 88.
  - **The file list:** `cases/INPUTS.sha256` in the v0.10 workspace, 40 files.
- **Two sizes with the same sampling:**

  | Size | Cell | Atoms | k-points | Irreducible | NBANDS |
  | --- | --- | --- | --- | --- | --- |
  | `gan4-k885` | primitive | 4 | 8×8×5 | 30 | 24 |
  | `gan16-k445` | 2×2×1 | 16 | 4×4×5 | 12 | 88 |

  The supercell's mesh folds from the primitive's. Their PBE energies per atom agree (−6.0765 eV, a short MacBook run).

### Z: the sizing step (untimed, the Mac mini)
- **The runs, for each size:**
  - the PBE precursor `W-<size>` on A, which must reach EDIFF;
  - then the HSE06 probe from it (one SCF step and the forces) on A and on S, `Gp-<size>-<A|S>`.
- **The projection:** the probe's step × 12 (`C-b12k884`'s SCF steps on both hosts), plus its time after the step and outside `LOOP+` (`phase10b.py size`). It sizes the workload and is not a measurement.
- **The rule:**
  - take the size whose projected A converged run is 2–5 h;
  - if both are, the one nearer 3.2 h on a log scale;
  - if neither is, it goes back to the user with a proposal before b1.
- **S's expectations** for b2 and b5 come from S's probe on the chosen size:
  - the selected FFT library serves requests (`some`) or none (`none`);
  - the small DGEMV fast path serves calls (`some`), or isn't checked (`skip`).

  They are written to `gan-frozen.txt` with the size, before b1.
- **b1's timeout:** 3× the projection, rounded up to 100 s.

### b1–b5 (the Mac mini)
- **b1** (`G1-<size>-A`): A converged from `W-<size>`, untimed. It must reach EDIFF.
- **The check after b1:** b1's phase weights, combined with v0.9b's Mac mini `b12` phase speedups (s_steps 2.408, s_after 3.408), should give weighted and naive figures at least 5% apart.
  - **The speedups used:** #83 named v0.8's, the M3 Max's 2.454 and 3.437. Every GaN run is on the Mac mini, so its own figures are used instead.
  - **What passing needs:** the forces must take at least 16% of b1's whole job (17% with the M3 Max's figures). `b12`'s converged runs had 12%.
  - **GaN is kept whatever the check gives (the user's decision, 4 Dec 2026, before b1).** The check is reported, not a stop, and the wurtzite ZnO fallback is dropped.
    - **What the decision followed:** the sizing probes, before b1. The 4-atom cell's probes on the Mac mini, and both sizes' untimed probes on the MacBook, put the forces at about 13% of a converged run, if it takes `b12`'s 12 SCF steps. That would leave the two figures about 4% apart with `b12`'s speedups, or about 5% with the 4-atom probes' own (2.24× on the steps, 3.54× on the forces).
    - **Why ZnO was dropped:** it has the same structure and similar chemistry, so its forces would likely take a similar share, at about 6 h more of the Mac mini.
    - **Why a gap under 5% still tests the model:** repeat runs on the Mac mini agree within about 1%.
    - **What the report says:** the actual gap, as the resolution of the success rule's second part, and plainly when it is below the 5% the plan asked for.
- **Timeouts after b1,** written to `tools/timeouts10b.txt` by the chain, each 3× and rounded up to 100 s:
  - fixed work: 3× (the A probe's whole job + one step);
  - converged runs: 3× b1's whole job.
- **b2** (`Ge-<size>-hse-<i>-<A|S>`): HSE06 fixed work from `W-<size>`, A S S A A S, n = 3. S's checks are v0.9's.
- **b3** (`Gc-<size>-<1–3>-A`): A converged, n = 3, whole job; each run must reach EDIFF. b1–b3 run as one chain (`chain10b.zsh B`).
- **b4:** S_pred and the naive figure (s_steps) from b2 and b3 (`phase10b.py predict`), and the range figure below, posted on #83 with a timestamp before b5.
- **The range figure (secondary; the user's decision, 4 Dec 2026, before b1):** the converged speedup from b2's fixed work alone, with no converged run.
  - **Why:** #81's model needs A's converged run for its weights. A user predicting their own calculation hasn't got one, and no one can know a run's SCF steps in advance.
  - **How:** per build, from b2's means: the time per SCF step, the time after the steps and the time outside `LOOP+`. A converged run of N steps then takes T(N) = N × step + after + outside, and S(N) = T_A(N) / T_S(N) (`phase10b.py range`).
  - **The reported figure:** its smallest and largest value for N = 8–20, a span around the suite's converged runs (12 and 16 steps), and whether S_obs falls inside.
  - **It doesn't count toward the success rule.**
  - **Back-tested after the fact on v0.9's `b12`:** the fixed work alone gives 2.46–2.54× (2.498× at 12 steps), and the observed 2.499× falls inside.
- **b5** (`Gc-<size>-<4–6>-S`, then `Gc-<size>-7-A`): S converged, n = 3, then one more A converged run to measure drift (`chain10b.zsh B5`).
- **Success, fixed before b1 (the user's rule):** |S_obs / S_pred − 1| ≤ 5%, and S_pred closer to S_obs than the naive figure is. The result is reported whatever it is, with the phase weights and speedups and the drift.
- **The limitation:** A's and S's converged runs can't be interleaved, because the prediction must come first. The drift run measures how far the host moved.
- **Agreement:**
  - every fixed-work pair must be `CPU A/B consistent` (`compare_runs.py --fixed-work`), and so must each converged S run against A's;
  - observables must agree within 1 meV and 0.001 μB, as in v0.9.
- **The crash rule:** v0.10a's.
- **The tools:**
  - `tools/chain10b.zsh` uses `chain10.zsh`'s launcher, checks and crash rule;
  - `tools/phase10b.py` is the phase model;
  - `tools/build_inputs10b.py` writes the inputs;
  - `tools/timeouts10b.txt` holds the timeouts;
  - `tools/launch.sh` gained one line, `CASES_10B`, so v0.10b's cases come from the v0.10 workspace.
- **Mac mini time:** Z about 1–3 h; b1–b3 and b5 about 15–24 h.

## 2. v0.10a: the checks and the selection (the Mac mini, 3–4 Dec 2026)
- **a0, the checks:** all six candidates passed, for both executables. None is excluded.
- **a1, the selection:** F_std = F_gam = `ac-neon`, Accelerate with the NEON FFTW.

### The copy (N0)
- **The executables and the workspace** were copied from the MacBook byte for byte (every file's digest compared). The twelve executables' digests are those in §1's builds.
- **Every library F loads is the same on both hosts:**
  - OpenBLAS `aeb5f40d…`, ScaLAPACK `f3a50c13…`, Homebrew FFTW `2eda1ef2…`, the NEON FFTW `9e5c7058…`, the ArmPL shim `0837f0b6…`, ArmPL `2af76452…` (at `/opt/arm` on the Mac mini);
  - the manifests' runtime dependencies are the same on both hosts.
- **Accelerate isn't:** libBLAS `7BA53698…` on the Mac mini (macOS 26B123), `1006FBFE…` on the MacBook (26B5091g).

### The guard and the FFT replay (no VASP)
- **#41's guard** (`make test-zgemm-guard` at `340db50`, full pass): the self-check caught 3 of 3 deliberate over-reads, and none of the 28,596 cases faulted. libBLAS `7BA53698…`, as above.
- **The FFT replay** (`tools/replay10.zsh`, ESTIMATE, one thread): the series' 16 complex grids on each of the three libraries, 48 results, all within the criterion (≤ 1e-12).

  | Library | Largest error against the reference |
  | --- | --- |
  | Homebrew FFTW | 8.6e-16 |
  | The NEON FFTW | 8.6e-16 |
  | ArmPL (its own library: the shim exports only the Fortran entry points) | 7.4e-16 |

### The check runs (N1, untimed and sampled)
Each completed with no backend, passed the library check, and was `CPU A/B consistent` with v0.9b's A run. The largest differences from A over the twelve runs are |ΔE| 9.3e-11 eV/atom, |ΔF| 1e-6 eV/Å and |Δstress| 1e-5 kB.

| Candidate | `b12` (`vasp_std`): BLAS samples / FFT samples | `g331g` (`vasp_gam`): BLAS samples / FFT samples |
| --- | --- | --- |
| `ob-brew` | OpenBLAS 918 / Homebrew FFTW 106 | OpenBLAS 2,340 / Homebrew FFTW 10 |
| `ob-neon` | OpenBLAS 990 / NEON FFTW 183 | OpenBLAS 2,565 / NEON FFTW 21 |
| `ob-armpl` | OpenBLAS 1,022 / ArmPL 368 | OpenBLAS 2,324 / ArmPL 79 |
| `ac-brew` | Accelerate 317 / Homebrew FFTW 120 | Accelerate 190 / Homebrew FFTW 16 |
| `ac-neon` | Accelerate 371 / NEON FFTW 173 | Accelerate 170 / NEON FFTW 30 |
| `ac-armpl` | Accelerate 387 / ArmPL 332 | Accelerate 212 / ArmPL 47 |

- The samples count calls out of VASP's own code: 5 s of one rank, on the library each call ran in.
- **The two `armpl` rows are from their second runs.** Their first `b12` runs failed only the first library rule, which §1 corrects. Their samples showed the same libraries, and they pass under the corrected rule, as do all ten samples taken before it.

### The selection (N2, a1: 4 Dec 2026, 00:22–11:03 UTC)
- **30 timed runs in 10.7 h** (38,454 s). Every run completed the first time with no backend, so there were no reruns and no exclusions.
- **The selection runs,** `LOOP+` in seconds, one run per candidate:

  | Candidate | `b12` | `g331s` | `vasp_std` geometric mean | `g331g` (`vasp_gam`) |
  | --- | --- | --- | --- | --- |
  | `ob-brew` | 4,664.5 | 1,667.5 | 2,788.9 | 680.2 |
  | `ob-neon` | 4,263.9 | 1,516.9 | 2,543.2 | 603.2 |
  | `ob-armpl` | 3,975.0 | 1,538.7 | 2,473.1 | 688.6 |
  | `ac-brew` | 2,755.3 | 1,128.7 | 1,763.5 | 636.6 |
  | `ac-neon` | 2,409.8 | 991.6 | 1,545.8 | **574.7** |
  | `ac-armpl` | **2,172.5** | 1,009.6 | **1,481.0** | 651.6 |

- **The pairs,** A B B A, with the first-ranked candidate as A:
  - **`vasp_std`, on `g331s`** (the case whose two selection runs sum lowest):
    - `ac-armpl` took 1,008.9 and 1,009.4 s, and `ac-neon` 988.5 and 991.2 s;
    - the means, 1,009.2 and 989.9 s, are 1.95% apart, inside 2%, so the simpler build wins: **F_std = `ac-neon`**;
    - `ac-neon` was also the faster in all four runs.
  - **`vasp_gam`, on `g331g`:**
    - `ac-neon` took 567.0 and 569.5 s, and `ob-neon` 613.4 and 603.6 s;
    - the means, 568.2 and 608.5 s, are 7.08% apart, so the faster wins: **F_gam = `ac-neon`**.
  - **Frozen** in `f-frozen.txt` at 09:18:57 and 11:03:07 UTC, with every candidate's figure.
- **Accelerate against OpenBLAS,** with the same FFT library:
  - 1.69–1.83× on `b12` and 1.48–1.53× on `g331s` (`vasp_std`);
  - only 1.05–1.07× on `g331g` (`vasp_gam`).
- **FFT libraries:** the NEON FFTW was the fastest on `g331s` and `g331g` with either BLAS. ArmPL was the fastest on `b12`, and the slowest on `g331g`.
- **F_std isn't the fastest build on `b12`:**
  - `ac-armpl`'s selection run took 10% less time there than `ac-neon`'s (2,172.5 against 2,409.8 s);
  - the rule ran the pair on `g331s`, where the two are within 2%;
  - this runs against §1's note that the overlap with the evaluation cases favours F. a2 reports its `b12` figures with `ac-armpl`'s selection run beside them.
- **A cross-check:** `ob-brew` is A's libraries without libvmb. Its runs are within 2.6% of v0.9b's A means: 4,664.5 against 4,548.5 s on `b12`, 1,667.5 against 1,663.4 s on `g331s`, and 680.2 against 664.0 s on `g331g`.

## 3. v0.10b: the sizing step (Z, the Mac mini, 4 Dec 2026, 11:04–12:26 UTC)
Untimed runs only. **The rule chose `gan16-k445`,** the 2×2×1 cell at 4×4×5. Its projected A converged run is 3.80 h, inside 2–5 h; `gan4-k885`'s is 0.72 h.

| Run | One SCF step (s) | After the step (s) | Whole job (s) | Projected A converged run at 12 steps |
| --- | --- | --- | --- | --- |
| `Gp-gan4-k885-A` | 186.5 | 336.4 | 524.3 | 2,576 s (0.72 h), forces 13.1% |
| `Gp-gan4-k885-S` | 83.1 | 95.0 | 179.6 | |
| `Gp-gan16-k445-A` | 986.9 | 1,833.8 | 2,822.6 | 13,678 s (3.80 h), forces 13.4% |
| `Gp-gan16-k445-S` | 578.0 | 772.1 | 1,352.0 | |

- **The precursors** reached EDIFF in 14 SCF steps (`W-gan4-k885`) and 16 (`W-gan16-k445`).
- **Every run** declared its build's configuration: A everything off, S v0.8's final configuration.
- **S's expectations for b2 and b5** come from `Gp-gan16-k445-S`, which is how the rule sets them:
  - the selected FFT library served no requests (`none`; GaN's grids aren't in its list), with no fallbacks;
  - the small DGEMV fast path served 1,504,051,200 calls over the ranks (`some`).

  These are in `gan-frozen.txt` with the size.
- **b1's timeout** is 41,100 s, 3× the projection.
- **The probes' own speedups** (one SCF step from the PBE start, not b2's measure):
  - `gan16-k445`: 1.71× on the step, 2.38× after it, 2.09× on `LOOP+`;
  - `gan4-k885`: 2.24×, 3.54× and 2.94×.

  With `gan16-k445`'s probes, the range figure would be 1.75–1.80× for 8–20 SCF steps. It is a preview from single steps, not b4's figure.
- **The tools on the Mac mini** were updated after Z ended, before any b1 run: `chain10b.zsh` (the check is reported, not a stop) and `phase10b.py` (the range figure). A dry run of b1–b3 passed the runner's preflight against `W-gan16-k445`. The timeouts for the short and converged runs are written after b1.

## 4. v0.10a: the MacBook check (a5, M2, 4 Dec 2026, 13:45–17:40 UTC)
- **The check run** (`Xm-ac-neon-b12-pbe`, untimed and sampled):
  - F_std (`ac-neon`, frozen on the Mac mini) completed with no backend and passed the library check: 867 samples in Accelerate's libBLAS and 260 in the NEON FFTW, the only FFTW loaded;
  - it was `CPU A/B consistent` with v0.8e's A run (`Se-b12-pbe-1-A`), with no difference in energy or forces.
- **Six timed runs in 3.9 h** (14,097 s), F T T F F T, `b12` HSE06 fixed work. Every run completed the first time.

  | Pair | F (`ac-neon`), `LOOP+` (s) | T (`v08d1`), `LOOP+` (s) | F ÷ T |
  | --- | --- | --- | --- |
  | runs 1, 2 | 2,788.7 | 1,895.1 | 1.472 |
  | runs 4, 3 | 2,778.8 | 1,889.2 | 1.471 |
  | runs 5, 6 | 2,810.9 | 1,879.1 | 1.496 |
  | mean | 2,792.8 ± 16.5 | 1,887.8 ± 8.1 | **1.48×** |

- **Agreement:** every pair is `CPU A/B consistent` (`compare_runs.py --fixed-work`, with F's run declared as having no backend, as the chain's own check does), and all six observables agree. The largest energy difference is 1.7e-9 eV/atom; the forces are identical.
- **T served as in v0.8:** no requests to the selected FFT library, and 2,426,941,440 small-DGEMV calls in each run, v0.8's count for `b12` HSE06.
- **Against v0.8e,** combined across stages as §1's a4 sets out:
  - T's mean is 1.5% above v0.8e's (1,859.5 s);
  - A→S on `b12` HSE06 was 2.82× in v0.8e, so **A→F = 2.82 ÷ 1.48 = 1.91×**;
  - F against v0.8e's A mean (5,247.5 s) directly is 1.88×.

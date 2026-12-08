# v0.10 results: a strong baseline and a prospective prediction

**Status: v0.10a's plan and setup (§1) were written on 3 Dec 2026, before any of its runs. a0 and a1 are done (§2): all six candidates passed the checks, and the selection chose `ac-neon` (Accelerate with the NEON FFTW) for both executables. v0.10b's plan (#83) was written into §1 on 4 Dec 2026, before any of its runs, and its sizing step chose `gan16-k445` the same day (§3). a5, the MacBook check, ran on 4 Dec 2026 (§4): T is 1.48× faster than F_std on `b12` HSE06 fixed work. a2 ran on 5–6 Dec 2026 and a3 on 6–8 Dec 2026, which ends v0.10a's runs (§5): T is 1.42× faster than F on `b12` HSE06 fixed work and 1.46× converged, 1.01–1.16× on the other HSE06 cases, and F is faster on three PBE cases. a4's report is in §5. a6 and a7, two follow-up tests, ran on 8 Dec 2026 (§5): T is 1.28× faster than `ac-armpl`, the fastest fixed build on `b12`, on HSE06 fixed work, and T with every DGEMV on Accelerate is 1.34× faster on the two `vasp_gam` PBE cases where F led. v0.10b's runs ended on 5 Dec 2026 (§6): S's converged runs gave 1.753× against the 1.759× posted on #83 before them (−0.37%), so #81's model passed its prospective test. §7 is the summary.** Tracking: #82 (v0.10a), #83 (v0.10b).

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

### a6 and a7: two follow-up tests (the Mac mini, added 8 Dec 2026, before their runs)
The user approved both on 8 Dec 2026, after a4.
- **Why:**
  - **a6:** in a1's single selection run on `b12`, `ac-armpl` took 10% less time than F (§2). a6 measures it in pairs. F doesn't change: §1's selection rule stands, and a6's figures are reported beside F's.
  - **a7:** F is 1.32× faster than T on `vasp_gam` PBE (§5). T sends unit-stride DGEMV on matrices above 1 MiB to OpenBLAS (v0.8a's rule), while F sends every call to Accelerate. a7 tests that one difference. v0.8a found every DGEMV on Accelerate 1.34–1.41× slower on `g331s` (`vasp_std`), so the outcome isn't assumed. a7 alone doesn't change T or its defaults.
- **a6** (`chain10.zsh P-b12`): `ac-armpl` (`v10-ac-armpl`) against T, `b12` PBE single point and HSE06 fixed work, A B B A A B (A = `ac-armpl`), n = 3, labels `Fa-b12-…`. Its checks and agreement are a2's. The report: `ac-armpl`→S with its pairs, and the combined A→`ac-armpl` and SAASKI's share over it, beside F's.
- **a7** (`chain10.zsh D-g331g D-v331`): T_d against T, `g331g` and `v331` (`vasp_gam`), PBE single point and HSE06 fixed work, A B B A A B (A = T_d), n = 3, labels `Fd-<sys>-…`.
  - **T_d** is T's `vasp_gam`, relinked from the same objects with libvmb built at T's commit (`2f0136d`) and T's build defaults, except `DGEMV_ROUTE_DEFAULT=0`: every DGEMV goes to Accelerate, v0.5–v0.7's route. The tiny-DGEMV fast path still serves the calls it served in T.
  - **The build:** its build identity differs from T's in that field only, and the executable (`7128728e…`, libvmb `33925eb4…`) differs from T's in 362 bytes. It has the same size and libraries, and the same relink script (`6ff6a80b…`). Manifest `v10g-td` on the Mac mini, with T's aggregator.
  - **Checks:** T_d's runs must declare the route `all` and otherwise T's configuration, and serve as T's do. Every pair must be `CPU A/B consistent`.
  - **The report:** T_d over T with its pairs, and a2's F times beside them, across sessions.
- **Order and time:** one detached chain (`chain10.zsh A6 A7`), a6 then a7, about 3.2 h and 2.8 h. The dry run of all 36 launches passed. The crash rule applies.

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
- **The host snapshots** (added 8 Dec 2026, with the data) flag a process other than VASP at 30% of a core or more around the check run and timed runs 1–4, and none around runs 5 and 6: one open app at 30–108% of a core each time and, between the check run and run 1, also Photos' analysis (`mediaanalysisd`, at 105–109%) and other processes. Every run is kept.
- **The data:** the rows of host `MacBook Pro`, stage a5, in `docs/data/v0.10-runs.tsv`, `-summary.tsv` and `-observables.tsv`, with each run's `OUTCAR` and `OSZICAR` in `docs/data/outputs/v0.10`.
- **Against v0.8e,** combined across stages as §1's a4 sets out:
  - T's mean is 1.5% above v0.8e's (1,859.5 s);
  - A→S on `b12` HSE06 was 2.82× in v0.8e, so **A→F = 2.82 ÷ 1.48 = 1.91×**;
  - F against v0.8e's A mean (5,247.5 s) directly is 1.88×.

## 5. v0.10a: the series, the converged runs, the report and two follow-up tests (a2–a4, a6 and a7, the Mac mini, 5–8 Dec 2026)
The data are the Mac mini's rows of stages a2, a3, a6 and a7 in `docs/data/v0.10-runs.tsv`, `-summary.tsv` and `-observables.tsv`, with each run's `OUTCAR` and `OSZICAR` in `docs/data/outputs/v0.10`. There, a6's `ac-armpl` runs carry the condition F with the manifest `v10-ac-armpl`, and a7's T_d runs the condition D.

### a2: the series (5–6 Dec 2026, 21:06–09:16 UTC)
- **61 timed runs in 12.2 h** (43,777 s), after v0.10b's runs. Every run completed the first time, so there were no reruns.
- **The drift run** (`Dr-b12-hse-A`): `LOOP+` 4,654.8 s against v0.9b's A mean of 4,548.5 s, **+2.34%**, outside the 2% §1 allows. It is reported, and the chain went on. T's own times moved by −4.6% to +3.0% against v0.9b's (the last column below).
- **F against T,** `LOOP+` in seconds, mean ± SD of three runs per build:
  - F→S is mean F over mean T, with the pair ratios (1/2, 4/3, 5/6) as its spread;
  - A→S is v0.9b's (RESULTS-v0.9 §2), so A→F = A→S ÷ F→S is combined across stages;
  - SAASKI's share of the gain over A is ln(F→S) / ln(A→S) (§1, a4).

  | System | Functional | F (`ac-neon`) | T | F→S | Pairs | A→S (v0.9b) | A→F | SAASKI's share | T against v0.9b |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | `b12` | PBE | 20.89 ± 0.16 | 16.48 ± 0.07 | **1.267×** | 1.263, 1.275, 1.264 | 1.56× | 1.23× | 53% | +0.5% |
  | `b12` | HSE06 | 2,395.8 ± 42.7 | 1,684.2 ± 3.6 | **1.423×** | 1.411, 1.404, 1.452 | 2.78× | 1.95× | 34% | +3.0% |
  | `c14` | PBE | 21.93 ± 0.07 | 19.48 ± 0.03 | **1.126×** | 1.124, 1.129, 1.124 | 1.37× | 1.22× | 37% | −1.8% |
  | `c14` | HSE06 | 1,157.6 ± 6.2 | 996.3 ± 0.8 | **1.162×** | 1.155, 1.167, 1.163 | 2.10× | 1.80× | 20% | +0.8% |
  | `g331s` | PBE | 680.2 ± 1.3 | 692.4 ± 1.3 | **0.982×** | 0.984, 0.983, 0.980 | 1.06× | 1.08× | — (F faster) | −4.6% |
  | `g331s` | HSE06 | 990.2 ± 6.9 | 933.4 ± 1.7 | **1.061×** | 1.067, 1.066, 1.050 | 1.76× | 1.66× | 10% | −1.1% |
  | `g331g` | PBE | 220.8 ± 0.6 | 291.5 ± 1.0 | **0.758×** | 0.755, 0.758, 0.760 | 1.14× | 1.50× | — (F faster) | +0.7% |
  | `g331g` | HSE06 | 568.2 ± 5.0 | 560.3 ± 1.2 | **1.014×** | 1.006, 1.017, 1.019 | 1.19× | 1.17× | 8% | +0.3% |
  | `v331` | PBE | 243.4 ± 2.4 | 319.8 ± 0.7 | **0.761×** | 0.769, 0.761, 0.754 | 1.15× | 1.51× | — (F faster) | +0.9% |
  | `v331` | HSE06 | 562.0 ± 3.9 | 553.5 ± 0.7 | **1.015×** | 1.009, 1.020, 1.018 | 1.19× | 1.17× | 9% | +0.4% |

- **Agreement:** all 30 pairs are `CPU A/B consistent` (`compare_runs.py`, with `--fixed-work` on HSE06 and F's run declared as having no backend), and every observable agrees. The largest differences are 8.3e-10 eV/atom, 1e-6 eV/Å and 1e-5 kB.
- **T's checks passed on every run:**
  - its declaration;
  - the selected FFT library served requests on `c14`, `g331g` and `v331`, and none on `b12` and `g331s`, with no fallbacks;
  - the small-DGEMV fast path served calls on every HSE06 run;
  - on `vasp_gam`, the plan cache served real-to-complex plans.
- **The host snapshots** (added 8 Dec 2026, with the data) flag a process other than VASP at 30% of a core or more at the opening of 43 of the 61 runs: mostly Photos' analysis (`mediaanalysisd`, 32 times, at 31–116% of a core) and Spotlight's indexer (`mds_stores`, 17 times, at 34–112%). A snapshot is one moment, not the run. Every run is kept.
- **SAASKI adds most over F on `b12` and `c14`:** 1.42× and 1.16× on HSE06, a third and a fifth of the gain over A, and 1.27× and 1.13× on PBE. On `g331s`, `g331g` and `v331` HSE06 it adds 1.01–1.06×, about a tenth of the gain or less; F alone gives most of it there.
- **`ac-armpl` beside F on `b12`** (§2): its selection run on `b12` HSE06 took 2,172.5 s (a1, one run), against F's 2,395.8 s here. T's mean is 1.29× faster than that run, across sessions, against 1.42× over F. So F isn't the fastest fixed build tested on `b12`, and against `ac-armpl`'s run SAASKI's share would be a quarter (25%), not a third. `ac-armpl` has no timed PBE or converged run on `b12`. (a6, below, then timed it in pairs on PBE and HSE06 fixed work.)
- **F is faster than T on three PBE cases** (reported as they are, §1):
  - `g331g` and `v331` (`vasp_gam`): by 1.32× and 1.31×;
  - `g331s`: by 1.8%.
- **Why F is faster there wasn't investigated.** (a7, below, then tested T's DGEMV route on `vasp_gam`.) What the runs show:
  - **The FFT library isn't the difference on `vasp_gam`.** T's reports show its selected library, the NEON FFTW that F links, serving every FFT plan on `g331g` and `v331`, and ArmPL none.
  - **The BLAS library separates the fixed builds on `g331g` PBE.** a0's check runs (one per candidate, untimed and sampled) took 235–248 s on the three Accelerate builds and 322–342 s on the three OpenBLAS ones. F's own took 235.2 s, against its 220.8 s here, and T's 291.5 s lies between the two groups.
  - **T keeps part of its BLAS on OpenBLAS there:** every DGEMV call (unit stride on tables above 1 MiB, v0.8a's rule: 27.2 million a run on `g331g` PBE) and the routines it doesn't route. F sends them all to Accelerate. In `ob-neon`'s sample, `dgemv_` took 2,016 of the main thread's 3,730 samples.
  - **On `g331s`,** ArmPL served every FFT plan, and a1 found the NEON FFTW the fastest there (§2). T's DGEMV calls stay on OpenBLAS there too (26.6 million a run).

### a3: the converged runs (6–8 Dec 2026, 09:16–04:19 UTC)
- **`C-v331`** (F_gam against T, 6 runs in 5.1 h, 18,343 s): every run reached EDIFF in 16 SCF steps.
- **`C-b12k884`** (F_std against T, 6 runs in 38.0 h, 136,667 s): every run reached EDIFF in 12 SCF steps. Every run of both cases completed the first time.
- **The times,** `LOOP+` in seconds, with a2's columns and the whole job's speedup (§1's measure for a3):

  | System | F (`ac-neon`) | T | F→S | Pairs | Whole job | A→S (v0.9b) | A→F | SAASKI's share | T against v0.9b |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | `v331` HSE06, converged | 3,088.2 ± 2.6 | 3,013.4 ± 2.5 | **1.025×** | 1.025, 1.026, 1.024 | 1.025× | 1.22× | 1.19× | 12% | −0.7% |
  | `b12` at 8×8×4, HSE06, converged | 27,001.6 ± 872.4 | 18,544.8 ± 114.5 | **1.456×** | 1.514, 1.445, 1.409 | 1.456× | 2.50× | 1.72× | 41% | −0.4% |

- **Agreement:** all six pairs are `CPU A/B consistent`. On `v331` the energies and forces are identical. On `b12` the forces are identical and the energies differ by at most 2.5e-8 eV/atom, no more than F's three runs differ from each other.
- **T's checks passed on every run,** as in a2: the small-DGEMV fast path served calls, and the selected FFT library served requests on `v331` and none on `b12`, with no fallbacks.
- **F's times on `C-b12k884` spread by 6%,** T's by 1.1%:
  - F's mean SCF step fell from run to run: 2,139 s (run 1), 2,036 s (run 4) and 2,007 s (run 5). T's stayed within 1.2% (1,401–1,417 s).
  - Within each run the steps varied by 1.4% at most, so the change came between runs, not from a burst within one.
  - The host snapshots don't separate run 1 from the others, and the cause wasn't investigated. They flag a background process at 55–221% of a core at the opening of runs 1, 2, 5 and 6: Spotlight's indexer (`mds_stores`) on runs 1, 2 and 5, with the highest figure on run 5, F's fastest. A snapshot is one moment of a run of five to eight hours. F's largest spread in a2 was also on `b12` HSE06 (an SD of 1.8%, against T's 0.2%).
  - All three runs are kept, with no reason found to exclude one. The two later pairs (1.445× and 1.409×) bracket a2's fixed-work figure for `b12` HSE06 (1.423×, at 6×6×4).

### a4: the report (8 Dec 2026)
v0.10a's runs are done: a2's ten cases, a3's two converged cases and a5's MacBook check. Every F/T pair is `CPU A/B consistent` (36 on the Mac mini, 3 on the MacBook), and no run of a2, a3 or a5 was excluded or repeated. The one result outside its allowance is a2's drift run (+2.34%, above).
- **What F is:** `ac-neon` for both executables, chosen by §1's rule on three HSE06 cases that a2 also measures (`b12`, `g331s` and `g331g`). §1 expected that overlap to favour F. On `b12` it didn't: `ac-armpl`'s selection run was 10% faster than `ac-neon`'s (§2), and T is 1.29× faster than that run, against 1.42× over F (a2, above). `ac-armpl` has no timed PBE, converged or MacBook run, so the `b12` figures below are against `ac-neon`.
- **SAASKI's own gain over F depends on the case:**
  - `b12`: 1.27× on PBE, 1.42× on HSE06 fixed work and 1.46× converged, half the gain over A on PBE (53%) and a third to two-fifths on HSE06 (34% and 41%). The MacBook gives 1.48× on HSE06 fixed work (§4).
  - `c14`: 1.13× on PBE and 1.16× on HSE06 (37% and 20%).
  - `g331s`, `g331g` and `v331` on HSE06: 1.01–1.06× on fixed work and 1.025× on `v331` converged (8–12%).
- **F is faster than T on three PBE cases:** `g331g` and `v331` by 1.32× and 1.31×, `g331s` by 1.8%. On these cases the fixed libraries alone give more than T's gain over A. The cause wasn't investigated; on `vasp_gam` it isn't the FFT library (a2, above).
- **A→F, the fixed libraries' part,** is 1.08–1.95× on a2's cases, against v0.9b's A→S of 1.06–2.78×. It is combined across stages (§1), so it carries their drift: A was 2.3% slower in a2's drift run than in v0.9b, and T's times moved by −4.6% to +3.0%.
- **On converged HSE06,** v0.9b's A→S splits into its two parts, combined the same way:
  - `b12` at 8×8×4: 2.50× = 1.72× from F's libraries × 1.46× from SAASKI;
  - `v331`: 1.22× = 1.19× × 1.025×.
- **Converged against fixed work:** F→S on the converged runs is close to the same system's fixed work, 1.025× against 1.015× on `v331` and 1.456× against 1.423× on `b12` (fixed work at 6×6×4), inside the converged pairs' spread. A against T gains less on `b12` converged than on fixed work (2.50× against 2.78×, v0.9b). By the combined figures the drop is in A→F (1.72× against 1.95×), and F→S doesn't fall.

### a6: `ac-armpl` against T on `b12` (8 Dec 2026, 13:33–16:48 UTC)
- **12 timed runs in 3.2 h** (11,687 s). Every run completed the first time.
- **`ac-armpl` against T,** `LOOP+` in seconds, mean ± SD of three runs per build, with a2's columns and a2's F→S beside them:

  | Functional | `ac-armpl` | T | `ac-armpl`→S | Pairs | A→S (v0.9b) | A→`ac-armpl` | SAASKI's share | F→S in a2 | T against v0.9b |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | PBE | 20.03 ± 0.11 | 16.40 ± 0.20 | **1.221×** | 1.226, 1.229, 1.208 | 1.56× | 1.28× | 45% | 1.267× | +0.0% |
  | HSE06 | 2,156.1 ± 7.3 | 1,689.7 ± 1.6 | **1.276×** | 1.272, 1.282, 1.274 | 2.78× | 2.18× | 24% | 1.423× | +3.3% |

- **Agreement:** all six pairs are `CPU A/B consistent` (as in a2, with `ac-armpl`'s run declared as having no backend), and every observable agrees. The forces are identical, and the energies differ by at most 8.3e-10 eV/atom.
- **T's checks passed on every run,** as in a2: its declaration, no requests to the selected FFT library, and 2,426,941,440 small-DGEMV calls in each HSE06 run.
- **The host snapshots** flag Photos' analysis (`mediaanalysisd`, at 75–99% of a core) at the opening of three runs: PBE runs 2 and 3 (T) and HSE06 run 4 (`ac-armpl`). Every run is kept.
- **`ac-armpl` is the fastest fixed build tested on `b12`.** `ac-neon` took 4% longer on PBE and 11% longer on HSE06 in a2 (20.89 and 2,395.8 s), across sessions. T's own means moved by −0.5% and +0.3% between a2 and a6.
- **a1's single run is confirmed.** It took 2,172.5 s (§2), against a mean of 2,156.1 s here, and a2's figure from it, 1.29×, is 1.276× with three pairs.
- **Against the fastest fixed build, SAASKI's own gain on `b12` is smaller than against F:** 1.28× on HSE06 fixed work, against 1.42×, and 1.22× on PBE, against 1.27×. Its share of the gain over A is a quarter on HSE06 (24%, against 34%) and under half on PBE (45%, against 53%). A→`ac-armpl` is combined across stages, as A→F is.
- **What a6 doesn't cover:** `ac-armpl` has no converged run and no MacBook run, so a3's and a5's `b12` figures are against `ac-neon` only. F doesn't change (§1).

### a7: T_d against T on `vasp_gam` (8 Dec 2026, 16:48–19:35 UTC)
- **24 timed runs in 2.8 h** (10,015 s: 4,960 s on `g331g` and 5,055 s on `v331`). Every run completed the first time.
- **T_d against T,** `LOOP+` in seconds, mean ± SD of three runs per build. T_d is T with every DGEMV on Accelerate (§1):
  - T→T_d is mean T over mean T_d, with the pair ratios (2/1, 3/4, 6/5) as its spread;
  - F's times are a2's, so F ÷ T_d is across sessions;
  - A→T_d = A→S (v0.9b) × T→T_d, combined across stages.

  | System | Functional | T_d | T | T→T_d | Pairs | F in a2 | F ÷ T_d | A→S (v0.9b) | A→T_d | T against a2 |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | `g331g` | PBE | 218.4 ± 0.9 | 293.5 ± 0.4 | **1.344×** | 1.350, 1.336, 1.345 | 220.8 | 1.011 | 1.14× | 1.53× | +0.7% |
  | `g331g` | HSE06 | 554.3 ± 2.4 | 561.9 ± 1.1 | **1.014×** | 1.018, 1.012, 1.011 | 568.2 | 1.025 | 1.19× | 1.21× | +0.3% |
  | `v331` | PBE | 238.9 ± 2.5 | 319.5 ± 0.6 | **1.337×** | 1.324, 1.340, 1.348 | 243.4 | 1.019 | 1.15× | 1.53× | −0.1% |
  | `v331` | HSE06 | 546.6 ± 2.7 | 554.7 ± 1.0 | **1.015×** | 1.019, 1.011, 1.015 | 562.0 | 1.028 | 1.19× | 1.21× | +0.2% |

- **Agreement:** all 12 pairs are `CPU A/B consistent` (with `--fixed-work` on HSE06; both builds carry the backend), and every observable agrees. The largest differences are 9.3e-11 eV/atom, 1e-6 eV/Å and 1e-5 kB.
- **The checks passed on every run:**
  - T_d declared the route `all` and T `stride+small`, each with the rest of T's configuration;
  - the selected FFT library served the same requests in both builds, with no fallbacks: 148,512 a run on `g331g` PBE and 2,262,088 on HSE06, and 164,601 and 2,243,782 on `v331`;
  - the small-DGEMV fast path served the same calls in both builds on HSE06 (409,546,368 a run on `g331g` and 401,718,660 on `v331`).
- **The host snapshots** flag a process other than VASP at 30% of a core or more around 18 of the 24 runs, of both builds: Photos' analysis (`mediaanalysisd`, at 41–103% of a core) and Spotlight's indexer (`mds_stores`, at 41–139%), with `fileproviderd` twice and `contactsd` and Mail once. Every run is kept.
- **The DGEMV route accounts for F's lead on `vasp_gam` PBE.** With every DGEMV on Accelerate, T is 1.34× faster on both cases. That is F's lead in a2 (1.32× and 1.31×), and T_d is level with F: F ÷ T_d is 1.011 and 1.019, across sessions.
- **On HSE06 the route matters little:** 1.014× and 1.015×. F ÷ T_d is 1.025 and 1.028 there, across sessions.
- **What a7 doesn't show:**
  - **`vasp_std`.** `g331s`, where F leads T by 1.8% on PBE, wasn't run. T's rule was set there in v0.8a, on the M3 Max, where every DGEMV on Accelerate was 1.34–1.41× slower than the rule (RESULTS-v0.8 §2.1). On the Mac mini, F sends every DGEMV to Accelerate and isn't slower than T on `g331s` PBE (a2), so the rule's gain isn't established on this host.
  - **The M3 Max.** T_d wasn't run there. Its only `vasp_gam` runs with every DGEMV on Accelerate are v0.8a's first night (0.99× and 1.02× against A on PBE), before the plan cache served `vasp_gam` (RESULTS-v0.8 §2.1).
  - **A new configuration.** T_d was built after a2's results, for the cases it was then run on. T and its defaults are unchanged (§1), and every reported gain stays T's.

### What a6 and a7 change in a4's report (8 Dec 2026)
a4's report, above, stands as written before a6 and a7. With them:
- **The fastest fixed build on `b12` is `ac-armpl`, not F.** Against it, SAASKI's own gain is 1.22× on PBE and 1.28× on HSE06 fixed work (45% and 24% of the gain over A), against 1.27× and 1.42× over F (53% and 34%). The converged figure (1.46×) and the MacBook's (1.48×) are against `ac-neon` only.
- **No fixed build is the fastest on every case.** `ac-armpl` leads on `b12`. On `g331s` HSE06, a1's pairs put `ac-neon` 1.95% ahead of it (§2).
- **Two of the three PBE cases where F is faster have a measured cause:** T's DGEMV route on `vasp_gam`. The third, `g331s` (1.8%), wasn't tested.
- **Three runs are deferred to v0.11** (the note of 8 Dec 2026 on #86): T_d against T on the M3 Max, every DGEMV on Accelerate against T on `g331s` on the Mac mini, and `ac-armpl` against T on `b12` converged.

## 6. v0.10b: the held-out prediction (b1–b5, the Mac mini, 4–5 Dec 2026)
**#81's model passed its prospective test.** S's converged runs gave **1.753×** against the **1.759×** posted on #83 before them (−0.37%). The naive figure, 1.696×, was 3.34% off. The data are the rows of stages b0–b5 in `docs/data/v0.10-runs.tsv`, `-summary.tsv` and `-observables.tsv`, with each run's `OUTCAR` and `OSZICAR` in `docs/data/outputs/v0.10`.

### b1 and the check (4 Dec 2026, 12:56–17:03 UTC)
- **`G1-gan16-k445-A`** reached EDIFF in 13 SCF steps, whole job 14,809.0 s. Z projected 13,678 s for 12 steps; with 13, the probe gives 14,664 s.
- **The check:** b1's forces took 12.4% of its job (w_after 0.124). With v0.9b's `b12` speedups (2.408 and 3.408), the weighted figure is 2.499× and the naive 2.408×, **+3.79%: under 5%.** It is reported, and GaN was kept (§1).
- **The timeouts** written after b1: 11,500 s for fixed work, 44,500 s for converged runs.

### b2: fixed work (4 Dec 2026, 17:03–21:51 UTC)
A S S A A S, mean ± SD of three runs per build, in seconds. The steps are ΣLOOP, as #81's model takes them.

| | `LOOP+` | The steps (ΣLOOP) | After the steps |
| --- | --- | --- | --- |
| A (`v09-off`) | 3,808.7 ± 11.8 | 1,975.1 | 1,833.6 |
| S (`v09-t`) | 1,936.0 ± 3.7 | 1,164.5 | 771.5 |
| Speedup | **1.967×** (pairs 1.969, 1.969, 1.965) | **1.696×** (s_steps) | **2.377×** (s_after) |

- **The probes predicted these:** Z's single-step probes gave 1.71× on the step and 2.38× after it (§3).
- **S's checks:** its declaration, no requests to the selected FFT library and no fallbacks (`none`, as Z set), and 1,893,335,040 small-DGEMV calls in each run.
- **Agreement:** all three pairs are `CPU A/B consistent` (`compare_runs.py --fixed-work`), with identical energies, forces and stress, and all six observables agree.

### b3: A converged (4–5 Dec 2026, 21:51–10:01 UTC)
- **Three runs,** each reaching EDIFF in 13 SCF steps: whole job 14,658.8, 14,594.0 and 14,569.5 s (14,607.4 ± 46.1 s).
- **The weights:** the forces took 12.5% of each run, so w_steps 0.8747 and w_after 0.1253.
- **b1–b3 took 21.1 h** (75,897 s).

### b4: the prediction (5 Dec 2026, 10:02 UTC)
- **Posted on #83** at 10:02:21 UTC ([comment](https://github.com/angzeli/vasp-saaski/issues/83#issuecomment-7436150980)), with the prediction file's sha256 (`ff5ccb28…`). S's first converged run started after it.
- **S_pred = 1 / (w_steps / s_steps + w_after / s_after) = 1.7592×.**
- **The naive figure** (s_steps) is 1.6961×, so the two are **3.72%** apart. That is below the 5% the plan asked for (§1), so the success rule's second part decides over a narrower band: S_obs had to exceed 1.728× for S_pred to be the closer.
- **The range figure:** 1.7383–1.7925× for 8–20 SCF steps (1.7636× at 12).

### b5: S converged and the drift run (5 Dec 2026, 10:02–21:05 UTC)
- **Three S runs,** each reaching EDIFF in 13 SCF steps, as A's did: whole job 8,335.5, 8,338.9 and 8,327.8 s (8,334.1 ± 5.7 s).
- **S_obs** = 14,607.4 ÷ 8,334.1 = **1.7527×** (whole job, b3 against b5).

  | Figure | Value | S_obs against it |
  | --- | --- | --- |
  | S_pred, posted before b5 | 1.7592× | **−0.37%** |
  | The naive figure (s_steps) | 1.6961× | +3.34% |
  | The range figure | 1.7383–1.7925× | inside |

- **Both parts of the success rule pass:** |S_obs / S_pred − 1| = 0.37%, inside 5%, and S_pred is closer to S_obs than the naive figure is.
- **Why it held:** the converged runs' own phase speedups match the fixed work's: 1.690× on the steps (fixed work 1.696×) and 2.373× after them (2.377×). The −0.37% comes almost entirely from the steps.
- **The drift run** (`Gc-gan16-k445-7-A`, after S's runs): 13 SCF steps, whole job 14,766.1 s, +1.09% against b3's mean. A's five converged runs (b1, b3 and the drift run) span 14,569.5–14,809.0 s, 1.6%. With the drift run counted in A's mean, S_obs is 1.7575× (−0.10%).
- **S's checks** as in b2, with 6,175,457,280 small-DGEMV calls in each run.
- **Agreement:** each S run is `CPU A/B consistent` with each of A's three, with identical energies, forces and stress, and every observable agrees.
- **Mac mini time:** b5 took 11.0 h (39,776 s), so b1–b5 took 32.1 h, more than §1's 15–24 h.

## 7. Summary: what the libraries give, and what SAASKI adds
v0.10 put two questions to v0.9's configuration, T, on the Mac mini (M5 Pro). v0.10a asked how much of T's gain over the OpenBLAS start a fixed choice of libraries gives without SAASKI (§2, §4, §5). v0.10b asked whether #81's model predicts a converged speedup on a workload it hasn't seen (§3, §6). The data behind every figure, with the `OUTCAR` and `OSZICAR` of each run, are in `docs/data` (`v0.10-runs.tsv`, `v0.10-summary.tsv`, `v0.10-observables.tsv` and `outputs/v0.10`).

### 7.1 The split of the gain
- **F is `ac-neon`:** VASP linked directly against Accelerate and the NEON FFTW, for both executables, chosen by §1's rule from six fixed builds (§2).
- **A→S splits into A→F, the libraries' part, and F→S, SAASKI's own:** per-call routing, plan reuse and the small-DGEMV kernel. F→S is measured in pairs. A→F is v0.9b's A→S ÷ F→S, combined across stages.

  | System | PBE, F→S | HSE06 fixed work, A→F | HSE06 fixed work, F→S | SAASKI's share | HSE06 converged, F→S |
  | --- | --- | --- | --- | --- | --- |
  | `b12` | 1.267× | 1.95× | **1.423×** | 34% | **1.456×** (at 8×8×4) |
  | `c14` | 1.126× | 1.80× | **1.162×** | 20% | |
  | `g331s` | 0.982× | 1.66× | **1.061×** | 10% | |
  | `g331g` | 0.758× | 1.17× | **1.014×** | 8% | |
  | `v331` | 0.761× | 1.17× | **1.015×** | 9% | **1.025×** |

- **Converged HSE06,** the figure a user sees: on `b12` at 8×8×4, v0.9b's 2.50× is 1.72× from F's libraries and 1.46× from SAASKI. On `v331`, 1.22× is 1.19× and 1.025×. F→S on the converged runs is close to the same system's fixed work, inside the converged pairs' spread.
- **Against the fastest fixed build on `b12`,** `ac-armpl`, SAASKI's own gain is 1.28× on HSE06 fixed work and 1.22× on PBE (a6), a quarter and under half of the gain over A. `ac-armpl` has no converged run.
- **On the M3 Max,** F→S on `b12` HSE06 fixed work is 1.48× (a5), against 1.42× on the Mac mini.
- **Every pair agrees:** all 57 timed pairs of a2, a3, a5, a6 and a7 are `CPU A/B consistent`, and every observable agrees.

### 7.2 Where a fixed build is faster, and why
- **F is faster than T on three PBE cases:** `g331g` and `v331` (`vasp_gam`) by 1.32× and 1.31×, and `g331s` by 1.8%.
- **On `vasp_gam` the cause is T's DGEMV route** (a7). T sends unit-stride DGEMV on matrices above 1 MiB to OpenBLAS, a rule set in v0.8a on `g331s` (`vasp_std`) on the M3 Max. With every DGEMV on Accelerate, T is 1.34× faster on both PBE cases, level with F, and 1.4–1.5% faster on HSE06.
- **T is unchanged.** T_d was built after a2's results, for the cases it was then run on, so it is a diagnosis and not a configuration. `g331s` and the M3 Max weren't tested.
- **No fixed build is the fastest on every case.** `ac-armpl` leads `ac-neon` on `b12` by 4% on PBE and 11% on HSE06, across sessions. `ac-neon` leads `ac-armpl` on `g331s` HSE06 by 1.95% (a1's pairs).

### 7.3 The held-out prediction (#83)
- **The workload,** `gan16-k445`, is 16-atom wurtzite GaN, a material outside the suite. Nothing was tuned for it (§1).
- **The prediction, 1.7592×,** was posted on #83 before any converged run on S. It comes from A's converged runs and both builds' fixed work, by #81's model as v0.9 fixed it.
- **S's converged runs gave 1.7527×,** −0.37% from it. Both parts of the success rule pass: the difference is inside 5%, and the prediction is closer than the naive figure (1.6961×, +3.34%).
- **So the model, fitted after the fact in v0.9, holds on one workload it hadn't seen.**

### 7.4 Read with v0.9's §4.3
- **v0.9 found that per-machine calibration isn't needed:** U, with the Mac mini's own routing table, gained nothing over T. That measurement stands.
- **a7 found a route that neither T nor U uses,** 1.34× faster on `vasp_gam` PBE on the Mac mini. v0.9c's calibration sweep pointed the other way: it lowered the unit-stride bound from 1 MiB to 512 KiB.
- **So §4.3 shows that the calibration tool's table doesn't help. It doesn't show that T's rules are the best available on the M5 Pro.** Whether the faster route belongs to `vasp_gam` or to the M5 Pro isn't known (§7.2).

### 7.5 Limits
- **One host** for everything but a5: the Mac mini. The MacBook ran one case, `b12` HSE06 fixed work.
- **F was chosen by rule on three HSE06 cases.** The fastest fixed build differs by case (§7.2), and `ac-armpl` was timed against T on `b12` only, with no converged run.
- **A→F is combined across stages,** so it carries their drift: a2's drift run was 2.34% above v0.9b's A, and T's times moved by −4.6% to +3.0%.
- **F's times on `C-b12k884` spread by 6%,** with no cause found. The pairs span 1.409–1.514×.
- **T_d is post hoc** (§7.2).
- **The prediction is one workload on one host.**
- **The hosts weren't silent.** The snapshots before and after each run flag a process other than VASP at 30% of a core or more around 107 of the Mac mini's 167 runs and 5 of the MacBook's 7, mostly Photos' analysis and Spotlight's indexer. No run was excluded for it.
- **Three runs are deferred to v0.11** (the note of 8 Dec 2026 on #86): T_d against T on the M3 Max, every DGEMV on Accelerate against T on `g331s` on the Mac mini, and `ac-armpl` against T on `b12` converged.

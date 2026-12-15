# v0.11 results: `vasp_ncl`

**Status: the plan and setup (§1) were written on 8 Dec 2026, before any run. The smoke tests passed on both hosts, and the preflight is done (§2): the user chose F1's 24×24×24 and W1's 12×12×1 meshes on 9 Dec 2026, and the inputs are frozen. Phase A ran on the Mac mini on 9 Dec 2026 (§3): every check passes, after a correction to the library check's rule for C made on the user's decision. v0.11b's profile (§4) and timed pairs (§5) ran there the same day: on the whole job C is 1.32× faster than the stock `vasp_ncl` on F1 and 1.39× on W1, and the interposer alone costs 0.8% on F1 and nothing measurable on W1. v0.11c's size series ran there from 9 to 11 Dec 2026 (§6): Fe keeps its gain at 16 atoms (1.35×, with and without spin-orbit coupling), and WSe₂'s falls with the size of the cell, to 1.13×, 1.01× and 1.06× at 12, 27 and 48 atoms. Neither stage's repeat on the M3 Max has run. v0.11d's validity step ran there on 11 Dec 2026 (§7) and failed: the stock `vasp_ncl` did not converge the HSE06 case in 200 SCF steps, where `vasp_std` took 21. So v0.11d has no timed run and makes no timing claim.**

v0.11 qualifies the third executable, `vasp_ncl`, with the backend (#45): PBE with spin-orbit coupling on ferromagnetic bcc Fe (F1) and monolayer 1H-WSe₂ (W1). Its exit gate (#86) is #45's Phase A, the correctness checks.

| Stage | Purpose | Host | Tracking |
| --- | --- | --- | --- |
| v0.11a | Phase A: `vasp_ncl` linked with the backend gives the stock results (done, §2–§3) | both, then the Mac mini | #45 §3 and §6; the gate, #86 |
| v0.11b | Phases B and C, the timed pairs and the interposer's overhead on F1 and W1 (done on the Mac mini, §4–§5; the MacBook repeat has not run) | Mac mini; MacBook repeat | #92 |
| v0.11c | An SOC size series, with its collinear Fe partner on `vasp_std` (done on the Mac mini, §6; the MacBook repeat has not run) | Mac mini; MacBook repeat | #94 |
| v0.11d | HSE06 on `vasp_ncl` without SOC (the validity step failed on the Mac mini, §7: no timed run; open for a retry) | Mac mini | #95 |
| v0.11e | The summary, the data export and the v0.11.0 release | — | #97 |

The stages after v0.11a were set by the user on 9 Dec 2026, after the gate. v0.11c and v0.11d were added to strengthen the manuscript: SOC at realistic sizes, and a hybrid on the spinor code path where VASP allows one. Each stage's detailed plan is written here before its runs.

**Split and relettered 9 Dec 2026, by the user:** v0.11 keeps the `vasp_ncl` work, and its other stages became v0.12 (`RESULTS-v0.12.md`). ChemRxiv version 3 and the submission follow v0.12.0 (#85). The letters above are the only ones in use. Commit messages before this one, and run names, tools and logs on the Mac mini, keep the old letters:

| Old name | Now | Tracking |
| --- | --- | --- |
| v0.11c (D1–D3) | v0.12a | #93 |
| v0.11d (the SOC size series) | v0.11c | #94 |
| v0.11e, its e1 (PBE0 on `vasp_std`) | v0.12b | #99 |
| v0.11e, its e2 (HSE06 on `vasp_ncl`) | v0.11d | #95 |
| v0.11f (the second held-out prediction) | v0.12c | #96 |
| v0.11g from a1ef77e on (what a referee will ask) | v0.12d | #98 |
| v0.11g before a1ef77e, then v0.11h (the summary and release) | v0.11e | #97 |

The labels inside a stage are unchanged: D1–D3, e1 and e2, b1–b5 and g1–g5. The plans that moved were first committed here before their runs, at 9455517 (D1–D3), 47c801e (Part 2) and a1ef77e (the referee questions), and the chain that runs them was started on the Mac mini on 9 Dec 2026.

**Added 14 Dec 2026, by the user, before its runs:** v0.11c's size series is repeated on the M3 Max (#94; its outline is in §1). On the same day v0.12 gained two stages, and its release stage became v0.12g (`RESULTS-v0.12.md`).

## 1. Plan and setup

### Decisions (the user, 8 Dec 2026)
- **The host was the MacBook** (M3 Max, 36 GB, 14 cores), recorded on #86. **On 9 Dec 2026 the user moved the gate's runs to the Mac mini** (M5 Pro, 18 cores, 64 GB), as the MacBook is in use: the MacBook ran the smoke test and the k-mesh preflight, and the mini runs the rest of the preflight and Phase A (#86, #45, amended).
- **The gate has no date.** It is decided when Phase A ends (#86, amended).
- **C is T's library:** libvmb at T's commit (`2f0136d`) with T's build defaults, so one library serves `vasp_std`, `vasp_gam` and `vasp_ncl`. v0.11 changes nothing under `src/`, `include/` or the `Makefile`.
- **T's Accelerate ZGEMM route stays on for `vasp_ncl`,** as v0.9 ran T on the Mac mini (RESULTS-v0.9 §1). This replaces the #41 lines of #45's §1 and §7. `vasp_ncl`'s ZGEMM shapes from Phase B go into #41's guard.
- **No F build (#82) for `vasp_ncl`:** the comparison is A, B and C, as #45 has it.
- **Hybrid functionals with SOC are left out** (#45 §1: VASP's known issue 116).

### Configurations

| | Configuration | Manifest | Executable |
| --- | --- | --- | --- |
| **A** | stock: the port's own `vasp_ncl`, OpenBLAS 0.3.34 and Homebrew FFTW 3.3.11, no libvmb | none | `61b06973424d…` |
| **B** | linked with libvmb, every build default off, the same libraries as A | `v11n-off` | `d09009194944…` |
| **C** | linked with T's libvmb by T's route (the ArmPL shim and the FFT selection) | `v11n-t` | `a5dbd83120dc…` |
| **C-p** | C with the profiling default on, for Phase B | `v11n-tp` | `0f62c46a5f85…` |

- A against B measures what the interposer costs. A against C is the whole gain. B against C is what enabling the backend changes.
- **`vasp_ncl` needs no new interposition.** The port's `build/ncl` objects import the same 182 symbols as `build/std`, and the two stock executables import the same symbols. They are compiled from the same sources and differ in two preprocessor flags.
- **In each relinked executable,** libvmb defines the 15 interposed entry points (`zgemm_`, `dgemv_`, `dgemm_` and the twelve `dfftw_*`), and none of them is still imported. `zdotc_` and `cdotc_` bind to OpenBLAS, as in T.

### How they're built (`tools/prep11.zsh` in the v0.11 workspace; no VASP run)
- **T's source:** a clone at `2f0136d`, source digest `7d46f3b7…`, the digest recorded with T. `make test` passes there.
- **T's library:** built with `FFT_SELECT_DEFAULT` (`select-m3max-v1.txt`) and `DGEMV_TINY_DEFAULT=3`, as v0.8's `tools/prep08d.zsh`. Its build identity equals the one recorded with T.
- **The proof that it is T's:** `vasp_std` relinked with it, by T's route, is T's executable byte for byte (`d3d87a9c26ed…`, manifest `v08d1`).
- **The SDK matters for that proof.** T's executable records the macOS 27.0 SDK's library versions. Without `SDKROOT`, Homebrew's gfortran links against its configured macOS 26 SDK, and the result differs from T's in 58 bytes: four recorded library versions, the UUID and one signature hash. The code is the same either way. Every relink here sets `SDKROOT` to the 27.0 SDK.
- **B** is the same source with `PLAN_CACHE_DEFAULT=0 DBLAS_ACCELERATE_DEFAULT=0 ZGEMM_ROUTE_DEFAULT=0 DGEMM_ACCELERATE_DEFAULT=0` and no FFT selection, linked against Homebrew's FFTW.
- **The manifests** are written by `scripts/make-binary-manifest.py --variant ncl --backend-header` (below), with T's commit and source digest. They declare the backend version T's rank reports declare (0.5.0), and pin the aggregator of T's commit (`09dfba796f03…`, the file T's manifests pin).
- **On the Mac mini (9 Dec 2026),** the four executables are the MacBook's, copied byte for byte, as v0.9 copied T: the mini's Command Line Tools differ, so a relink there would rebuild libvmb into different machine code. The manifests `v11n-t`, `v11n-off` and `v11n-tp` were written there by the same script and arguments. Each records the same executable, backend and toolchain as the MacBook's, and every runtime library resolves to a file with the same digest. A runs through a stock port root: the mini's copy of the port runner, with the port's `vasp_ncl` (`61b06973…`, its recorded digest).
- **The relinked executable is named `vasp_std_vmb` for every build.** The manifest's variant, checked against the object directory, says which executable it is.

### Tools changed in v0.11
- **`make-binary-manifest.py`:** `--variant ncl`, and `--backend-header`, which names `include/vmb.h` of the checkout the linked library was built from.
- **`compare_observables.py`** reads noncollinear runs:
  - Before v0.11 it read only the x components of the moments, so two `vasp_ncl` runs that differed in z passed.
  - The total moment and each site's moment are compared per Cartesian component.
  - The band edges are checked only when both runs have a gap. In a metal the edge at 0.5 occupation is not a stable observable, and its rows are marked `info`.
  - `--kpoint` compares the eigenvalues at a k-point of the mesh, and `--splitting` the energy between the two highest occupied bands there.
  - A noncollinear run cannot be paired with a collinear one.
- **`compare_runs.py`:** `--force-tol` and `--stress-tol` hold single points to a limit too, both runs must agree on `LNONCOLLINEAR` and `LSORBIT`, and `--phases` prints each run's time per OUTCAR timing line.
- **`vmb_shapes.py --per-rank`** adds one row per rank to the census and the profile. `vmb_profile.py` counts any `vasp_` image as VASP's own code.

### Cases
- **`si-soc-fixture`:** the port's own SOC fixture (2-atom Si, Γ only), copied unchanged. #45 §3.4 starts there.
- **The structures (the user, 8 Dec 2026)** are read from two CIF files of the Crystallography Open Database and are not relaxed, as the series' other cells:
  - **F1, bcc Fe:** COD 9006587, from Zhang and Guyot, *Phys. Chem. Minerals* 26, 206–211 (1999), doi:10.1007/s002690050178: the sample at 0 GPa and 298 K, a = 2.8654 Å. One atom, in the primitive cell.
  - **W1, monolayer 1H-WSe₂:** cut from bulk 2H-WSe₂, COD 9012193, from Schutte, de Boer and Jellinek, *J. Solid State Chem.* 70, 207–209 (1987), doi:10.1016/0022-4596(87)90057-0: a = 3.282 Å, c = 12.96 Å, Se at z = 0.6211. The layer keeps the bulk's in-plane positions and its Se heights (Se–Se 3.341 Å, W–Se 2.526 Å).
- **The other inputs (the user, 8 Dec 2026, before the preflight):**
  - **W1's cell height** is 20 Å, which leaves 16.66 Å of vacuum.
  - **Potentials:** PAW_PBE `Fe_pv` (02Aug2007), `W_sv` (04Sep2015) and `Se` (06Sep2000).
  - **Γ-centred meshes for the k-point convergence:** 12×12×12, 16×16×16 and 20×20×20 for F1 (24×24×24 and 28×28×28 added by the user on 9 Dec 2026, when the first three did not settle the energy and moment); 9×9×1, 12×12×1 and 15×15×1 for W1, each of which contains K. The user picks one per system after the preflight: 24×24×24 for F1 and 12×12×1 for W1 (9 Dec 2026, §2).
  - **Moments:** `SAXIS = 0 0 1`. F1 starts from 2.5 μB along it; W1 starts non-magnetic.
  - **The k-point whose eigenvalues are compared:** Γ for F1, and K for W1, with the valence-band splitting there.
  - **F1's `NELM` is 400 (the user, 9 Dec 2026),** in place of the common 120. With 120, the 16×16×16 mesh did not reach `EDIFF`: on the Mac mini its energy wandered by about 1 meV over the 120 steps. Only the step limit changes. The earlier F1 runs (12×12×12 on the MacBook, 16×16×16 on the mini) are kept aside and not used; F1's preflight is rerun on the mini with the new inputs.
  - **Left at VASP's defaults:** `ISYM`, `GGA_COMPAT` and `NBANDS`. The smearing is the series' (Gaussian, 0.05 eV) for both systems.
- **What every case has:** v0.8's common settings and its `pbe-sp` role (RESULTS-v0.8 §1), `LSORBIT`, and `LORBIT = 11`, which the site-moment check needs. Each run is a single point from scratch, run to convergence.
- **A, B and C read the same case directory,** so every setting is identical across them.
- **Layout:** the series' 8 ranks, NCORE 1 and KPAR 1 (2 ranks for the fixture, as the port ran it).

### Steps (`tools/chain11.zsh`; untimed up to the gate)

| Step | What | Runs |
| --- | --- | --- |
| `S-si` | The smoke test: A, B and C on the fixture, then the checks | 3 |
| `K-fe1`, `K-wse2` | The preflight: A on each mesh. Its energies and moments (and W1's gap and splitting at K) are the basis of the user's choice of mesh. `K_CASES` limits a step to named meshes | one per mesh |
| the freeze | `tools/freeze11.zsh` records the two chosen cases and the digest of `cases/INPUTS.sha256` (#45 §2). The later steps refuse to run without it | — |
| `A-fe1`, `A-wse2` | Phase A: A, B and C to convergence, each sampled once for 5 s, then the checks. This is the gate | 6 |
| `B-<sys>` | Phase B: C-p, sampled for 20 s; the per-rank census, the profile and the phase times | after the gate |
| `T-<sys>` | The timed pairs, A C C A A C, the whole job to convergence, nothing sampled | after the gate |

- **One VASP run at a time,** through the launcher's gates (memory pressure, free memory, no other VASP, disk space).
- **A run that does not complete, or fails a check, stops its step.** Nothing is rerun.
- **Timeouts only stop a hung run:** 2 h for a preflight run (more where a mesh needs it), and afterwards 3× the chosen case's preflight time, at least 600 s.
- **The times of these untimed runs are not reported.** They set timeouts and estimates only.

### Checks (#45 §6; fixed before any run)
- **Every run** completes and reaches `EDIFF`.
- **A** shows no backend. **B and C** give complete per-rank evidence and declare their configuration:
  - B: `openblas false+kinds fftw off off/off sel:off tiny:off` (what T's source declares with every default off);
  - C: T's declaration, as v0.9's and v0.10's chains check it.
- **Libraries, from one sample of a running rank** (`tools/libcheck11.py`): in A and B, the executable's BLAS calls run only in OpenBLAS and its FFTW calls only in Homebrew's FFTW; in C, only in OpenBLAS or Accelerate, and in ArmPL or the selected NEON FFTW. Whether Accelerate was sampled is reported, not required: the rank reports count those calls.
- **Agreement, for A–B, A–C and B–C** (`tools/check11.py`):

  | Observable | Limit |
  | --- | --- |
  | Total energy | 1e-5 eV/atom |
  | Forces | 1e-4 eV/Å, largest component |
  | Stress, when printed | 0.1 kbar, largest component |
  | Total and site moments | 0.001 μB per Cartesian component |
  | Eigenvalues at the system's k-point; W1's valence-band splitting at K | 1 meV |
  | SCF | both converge; the step counts are recorded |

- **W1 and the fixture** must also stay non-magnetic: every moment component within 0.001 μB in each run.
- Agreement with stock VASP shows the backend is consistent with it. It is not a check of VASP's own accuracy.

### The gate (#86)
- When Phase A ends, each check's result is recorded on #86 with its evidence.
- **If Phase A passes,** v0.11 goes on to Phases B and C and the timed pairs, and v0.11.0 is the release behind ChemRxiv version 3 (#85).
  - **Changed 9 Dec 2026, by the user:** version 3 follows v0.12.0, and v0.11.0 is the `vasp_ncl` release before it.
- **If it doesn't,** v0.11 stops there and #45 moves to a follow-up (#86's rule).
- **The timed pairs follow on the gate's host,** the Mac mini, once Phase C has settled C.

### D1–D3
The three runs deferred from v0.10a are v0.12a's (#93). Their plan is in `RESULTS-v0.12.md` §1.

### The Mac mini's remaining runs: Part 1 and Part 2 (the user, 9 Dec 2026, before their runs)
Every remaining Mac mini run of v0.11, as v0.11 then stood, goes in two starts. Since the split of 9 Dec 2026 the chain serves two versions: stages 1, 3 and 5 are v0.11's, and stages 2, 4, 6 and 7 are v0.12's (`RESULTS-v0.12.md`). The chain itself is unchanged.
- **Part 1** is #92's Phase B profile and #41's guard.
- **Then the user decides Phase C.**
- **Part 2** is everything else, in one detached chain (`tools/run11all.zsh`).

The MacBook's runs (v0.12a's D1, and #92's repeat on the M3 Max) are not part of either.

**Part 2's stages, in order.** Each stage is independent: one that stops is recorded, and the next starts.

| Stage | Issue | Runs | Rule within the stage | Stage since the split |
| --- | --- | --- | --- | --- |
| 1 | #92 | F1, W1: A C C A A C (the gain) and A B B A A B (the interposer's cost), n = 3 each | — | v0.11b |
| 2 | #93 D2 | T_d-std against T, `g331s`, PBE then HSE06 fixed work, n = 3 each | — | v0.12a |
| 3 | #94 | Sizing: one stock and one C run per case, untimed; then #41's guard on their shapes; then A C C A A C per kept case | a case whose stock run exceeds 3 h is dropped; a guard fault stops the timed runs | v0.11c |
| 4 | #95 e1 | PBE0 on `b12`, the series' A against T, fixed work from `W-b12`, n = 3 | — | v0.12b (#99) |
| 5 | #95 e2 | The validity runs, then A C C A A C on `vasp_ncl` | the timed runs need the validity check's PASS | v0.11d |
| 6 | #96 | NiO: sizing, b1–b3, the prediction posted on #96, b5 | the T converged runs need the post confirmed on #96 within 24 h | v0.12c |
| 7 | #93 D3 | `ac-armpl` against T, `b12` at 8×8×4, converged, n = 3 | — | v0.12a |

**The cases of stages 3–6,** built by `tools/build_inputs11.py` and `tools/build_inputs11f.py`:
- **#94, with #45's settings:**
  - WSe₂ supercells of W1: 2×2×1 (12 atoms, 6×6×1), 3×3×1 (27 atoms, 4×4×1) and 4×4×1 (48 atoms, 3×3×1). Their meshes fold W1's exactly; K folds to K′, Γ and K. The "splitting" checked there is between the two highest occupied bands at that k-point, an agreement check rather than the K splitting itself.
  - Fe: 16 atoms, 2×2×2 conventional cells, at 9×9×9, PBE+SOC on `vasp_ncl`; and the same cell collinear on `vasp_std`, the series' A against T.
- **#95:**
  - **e1** is v0.12b's (#99): its case is in `RESULTS-v0.12.md` §1.
  - **e2:** Co₃O₄ (`c14`, antiferromagnetic) at Γ-centred 2×2×2, HSE06 from scratch (`NELM` 200; the runner refuses noncollinear restarts). It runs on `vasp_ncl` without SOC (`LNONCOLLINEAR`, moments along z, `NBANDS` 128) and on `vasp_std` (`ISPIN` 2, `NBANDS` 64).
  - **e2's validity limits:** energy 1 meV per atom, each site's moment 0.01 μB, gap 10 meV. If they aren't met, or the `vasp_ncl` run exceeds 5 h, e2 makes no timed run.
  - **Why the check:** VASP's known issue 116 (open since 6.6.0) concerns `vasp_ncl` hybrids with `LSORBIT`, or with k-point sets not closed under k → −k. e2 uses neither, which is why the check comes first.
- **#96** is v0.12c's: the NiO case and its rules are in `RESULTS-v0.12.md` §1.

**C is T for every Part 2 run.** Timeouts are 3× each case's sizing or preflight run, at least 600 s; D2's and D3's are v0.10's. The checks are §1's and Phase A's.

### v0.11c's repeat on the M3 Max (the user, 14 Dec 2026, before its runs)
The size series ran on the Mac mini only (stage 3 of Part 2), and #92's repeat on the M3 Max covers F1 and W1. The cases the Mac mini kept are repeated on the MacBook (#94):
- **Cases:** W2, W3, W4, F16 and F16s, with the Mac mini's inputs.
- **Runs, as on the Mac mini:** the sizing step (one stock and one C run per case, untimed), then #41's guard on the C runs' shapes with the MacBook's Accelerate, then A C C A A C per case (F16s: A against T), n = 3.
- **A case is dropped** if its stock sizing run takes more than 4 h on the MacBook, and the drop is recorded (the user, 14 Dec 2026). The Mac mini's limit was 3 h. A sizing run is capped at 5 h there.
- **The MacBook is busy with the user's other work during the sizing step** (six other processes held six cores when it started, on 14 Dec 2026), so a sizing run's time there is disturbed. A drop by time is therefore provisional: a case dropped for its time, or stopped by the cap, is sized again on a quiet host before the timed pairs, and only that second run can drop it. The sizing runs are untimed, and their times are not reported.
- **Checks:** §1's and Phase A's, as on the Mac mini.
- **Order:** after #92's repeat on the M3 Max.
- **Estimate:** about two days, a guess.

### The M3 Max repeats in one chain (the user, 15 Dec 2026, before the runs)
#92's and #94's repeats on the M3 Max open one detached chain on the MacBook, which then runs v0.12's MacBook runs (RESULTS-v0.12 §1). It starts on a quiet MacBook when the user says so. The MacBook is kept free of other work for the chain's length, unlike during the sizing step.

| Order | Issue | Runs | Labels |
| --- | --- | --- | --- |
| 1 | #92 | K's stock run of F1's frozen mesh (`fe1-k242424-soc-sp`), untimed, which sets F1's timeouts; then A C C A A C and A B B A A B on F1 and W1, the whole job, n = 3 each | `Nk-fe1-k242424-soc-sp-A`; `Nt-<sys>-<i>-<A\|C>`, `No-<sys>-<i>-<A\|B>` |
| 2 | #94 | A C C A A C on each case the sizing kept (F16s: A against T), the whole job, n = 3 | `Nx-<case>-<i>-<A\|C\|T>` |
| — | v0.11.0 | a pause for the release tests, at most 24 h | — |

- **The sizing kept all five cases,** W2, W3, W4, F16 and F16s, and #41's guard passed on their sizing runs' shapes with the MacBook's Accelerate. No case was dropped, so none is sized again.
- **Timeouts:** 3× each case's stock preflight or sizing run, rounded up to 100 s, at least 600 s, as on the Mac mini. They only stop a hung run. The sizing and preflight runs are untimed, and their times are not reported.
- **The pause:** the release tests (`make test`, `make test-python`) can't run on a host while a timed chain runs there, so the chain stops for them after stage 2 and goes on when they finish, or after 24 h.
- **Rules as Part 2's:** each stage is independent; within a stage, a step that stops ends the stage; each step's runs are preflighted just before it; one VASP run at a time; nothing rerun; C is T. The checks are §1's and Phase A's.
- **Estimate:** about two days for both stages, a guess.

### The questions the manuscript leaves open
They are v0.12d's (#98). The plan's outline is in `RESULTS-v0.12.md` §1.

## 2. The smoke tests and the preflight (8–9 Dec 2026)
The data are each run's `OUTCAR`, `OSZICAR` and `vasprun.xml`, kept outside the repository. These runs are untimed, and their times are not reported: the MacBook was busy with other work during its runs.

### The smoke tests (`S-si`)
A, B and C on the port's Si SOC fixture, on the MacBook (8 Dec, 22:50 UTC) and then on the Mac mini (9 Dec, 10:11 UTC), the copied executables' first run there:
- every run completed, reaching `EDIFF` in 12 steps;
- A shows no backend; B and C give complete per-rank evidence and declare their configurations (§1);
- A–B, A–C and B–C are CPU A/B consistent (`compare_runs.py --force-tol 1e-4 --stress-tol 0.1`), and their observables agree: band edges, eigenvalues at Γ, and every moment component zero.

### The preflight (`K-fe1`, `K-wse2`): A on each mesh
**W1** (the MacBook, 9 Dec): every run reached `EDIFF` in 24 steps and stayed non-magnetic (every moment component 0.0000 μB). The gap is direct, at K.

| Mesh | k-points | Energy per atom (eV) | Δ from 15×15×1 (eV/atom) | Gap at K (eV) | Splitting at K (eV) |
| --- | --- | --- | --- | --- | --- |
| 9×9×1 | 19 | −7.471883717 | +6.9e-5 | 1.3545 | 0.4600 |
| 12×12×1 | 31 | −7.471947567 | +4.7e-6 | 1.3547 | 0.4599 |
| 15×15×1 | 46 | −7.471952267 | 0 | 1.3547 | 0.4600 |

**F1** (the Mac mini, 9 Dec, `NELM` 400): every run reached `EDIFF`; the x and y moments are zero.

| Mesh | k-points | SCF steps | Energy per atom (eV) | Δ from the mesh before (meV) | Moment along z (μB) | Δ from the mesh before (μB) |
| --- | --- | --- | --- | --- | --- | --- |
| 12×12×12 | 242 | 45 | −8.282713 | — | 2.2853 | — |
| 16×16×16 | 554 | 124 | −8.280508 | +2.21 | 2.2685 | −0.0168 |
| 20×20×20 | 1,062 | 45 | −8.281781 | −1.27 | 2.2428 | −0.0257 |
| 24×24×24 | 1,814 | 46 | −8.280498 | +1.28 | 2.2413 | −0.0015 |
| 28×28×28 | 2,858 | 125 | −8.281319 | −0.82 | 2.2324 | −0.0089 |

- **With `NELM` 120,** the 16×16×16 run did not reach `EDIFF`; the user raised it to 400 (§1). The 12×12×12 run with 120, on the MacBook, gives the same steps, energy and moment as the mini's with 400 (moment within 2e-7 μB).
- **F1 converges slowly with the mesh.** The energy alternates, with a swing that shrinks from 2.2 to 0.8 meV, and the moment falls by less each time. The series' Gaussian smearing (0.05 eV) is narrow for a metal.
- **24×24×24 is the first mesh within 1 meV per atom and 0.01 μB of the next denser one** (28×28×28: 0.82 meV, 0.0089 μB), narrowly.

### The choice and the freeze
- **The user chose 24×24×24 for F1 and 12×12×1 for W1** on 9 Dec 2026, from these tables.
- `tools/freeze11.zsh` recorded them on the Mac mini at 14:27 UTC, with `cases/INPUTS.sha256` at `7f8d20df…`, the same file on both hosts.

## 3. Phase A, the gate (the Mac mini, 9 Dec 2026)
The data are each run's `OUTCAR`, `OSZICAR`, `vasprun.xml`, rank reports, sample and `lsof` listing, and the tables `check11-fe1.txt` and `check11-wse2.txt`, kept outside the repository. The runs are untimed.

### The runs
- **A first attempt (14:28 UTC) stopped after each system's A run,** because of a fault in the tools, not in the runs: the library check read a helper from a MacBook path the mini doesn't have. The helper now sits beside the check. The two A runs completed and passed every check, and were set aside unused: Fe's matched its preflight run within 1.3e-6 eV/atom (45 steps against 46), and W1's matched the MacBook's preflight run exactly.
- **The restart (14:36–14:52 UTC) ran all six runs.** Each completed and reached `EDIFF`. A shows no backend. B and C give complete per-rank evidence and declare their configurations (§1).
- **The step stopped after C's library check failed** (below), before writing the agreement tables. They were then written by hand with the same command (`tools/check11.py`).

### Agreement (#45 §6): every check passes, for A–B, A–C and B–C on both systems

| | F1, 24×24×24 | W1, 12×12×1 |
| --- | --- | --- |
| SCF steps, A / B / C | 46 / 46 / 47 | 24 / 24 / 24 |
| Energy, worst pair | 5.7e-7 eV/atom (B–C) | identical to the printed digits |
| Forces | zero in every run (one atom) | identical |
| Stress, worst pair | 0.025 kB (B–C) | identical |
| Moments, per Cartesian component | ≤ 8e-7 μB | 0.0000 μB in every run: non-magnetic |
| Eigenvalues | at Γ, worst 0.1 meV | at K, identical; the splitting is 0.4599 eV in all three |

- **F1's band-edge rows were checked, not marked `info`:** its 0.5-occupation "gap" is 3.1 meV in every run, so the parser's metal rule (no gap in either run) did not apply. They agree exactly.

### Libraries (#45 §3.2)
- **A and B pass:** the executable's BLAS calls ran only in OpenBLAS, and its FFTW calls only in Homebrew's FFTW, the only one mapped.
- **C failed the check as first written, on both systems, and passes the corrected rule.**
  - The first rule required a frame named `dfftw_*` or `fftw_*` called from the executable, as v0.10's check did for builds without libvmb. In C, libvmb is linked into the executable and calls ArmPL through function pointers, so the frames under VASP's FFT routines are ArmPL's own (`armpl::fft::…::execute`), and no FFTW-named frame was sampled.
  - **The user decided on 9 Dec 2026, after seeing this, to correct the rule for C:** the executable's FFT work must be sampled in ArmPL or the selected NEON FFTW, whatever the frame's name, and in no other FFT library. The rest of C's rule, and A's and B's, is unchanged. The saved samples were checked again; nothing was rerun.
  - **Under it:** F1's C sample has 640 samples of FFT work in ArmPL, and W1's 1,586. BLAS ran only in OpenBLAS and Accelerate. ArmPL is mapped, and Homebrew's FFTW isn't.
- **C's rank reports, over all 8 ranks:**
  - the FFT library is ArmPL; the plan cache served `dft_3d` plans 27,120,588 times on F1 (16 misses) and 419,296 times on W1 (16 misses);
  - the selected NEON FFTW served no plans: `vasp_ncl`'s grids are not among the selection's problems, as for `b12` in v0.10;
  - **Accelerate's ZGEMM route served 248 calls on W1, without a fault** (none on F1), the route #41 is about;
  - the tiny DGEMV path served 43,350,272 calls on F1 and none on W1.

## 4. Phase B: the profile (Part 1, the Mac mini, 9 Dec 2026)
C-p, T's library with the profiling build default on, ran once on F1 and once on W1, untimed, each sampled for 20 s (`chain11.zsh B-fe1 B-wse2`). The profiling itself cost about 1–2% on `LOOP+` against C's Phase A runs. These are shares of a profile, not timings.

| Share of each rank's time | F1, 24×24×24 | W1, 12×12×1 |
| --- | --- | --- |
| FFT execution (ArmPL) | 19% | 38% |
| FFT planning | 0.05% (the plan cache served 27.2 million `dft_3d` plans, 16 misses) | 0.25% |
| ZGEMM | 6.4% | 9.1% |
| DGEMV | 1.5% | 3.5% |

| Share of busy samples | F1 | W1 |
| --- | --- | --- |
| MPI and runtime | 64% | 14% |
| VASP's own code | 18% | 55% |
| BLAS `gemm` | 0.3% | 22% |

#45 §4's questions:
- **Time in the accelerated kernels:** mostly FFT execution, which already runs in ArmPL with the plan cache. ZGEMM and DGEMV together are 8–13%.
- **The spinor BLAS shapes:** almost all small. Of 671 distinct ZGEMM shapes over the two systems, 20 reach the shape rule's Accelerate route, all on W1. F1 sends none.
- **The plan cache:** it covers the transforms; 16 misses per run.
- **The ranks:** wall times are even. On F1, two ranks make fewer ZGEMM calls than the others (3.45 million against 5.62 million).
- **What isn't handled:**
  - On F1, MPI dominates the busy samples: a 1-atom cell with 24 bands over 8 ranks.
  - On W1, the samples' 22% in `gemm` is more than the 9% the interposer counts. The rest is most likely ScaLAPACK's own matrix products, which bind to OpenBLAS directly and don't pass through libvmb.
- **#41's guard** (`tools/guard11.zsh`, the repository's `zgemm_guard.c`, one thread), on every ZGEMM shape of Phase A's C runs and of these runs:
  - the self-check caught 3 of 3 deliberate over-reads;
  - 2,724 cases ran (operand guards on all 671 shapes, Guard Malloc on the 20 routed ones), and none faulted.

## 5. v0.11b: Phase C's decision and the timed pairs (the Mac mini, 9 Dec 2026, 17:47–18:52 UTC)
The data are `docs/data/v0.11b-runs.tsv`, `v0.11b-summary.tsv` and `v0.11b-observables.tsv`, with each run's `OUTCAR` and `OSZICAR` in `docs/data/outputs/v0.11b`. These are v0.11's first timed runs: 24 runs on `vasp_ncl`, PBE with spin-orbit coupling, each the whole job to `EDIFF`, with nothing sampled.

### In short

| | F1: bcc Fe, 1 atom, 24×24×24 | W1: monolayer WSe₂, 3 atoms, 12×12×1 |
| --- | --- | --- |
| **A→C, the whole job** | **1.318×** (265.6 s to 201.5 s) | **1.385×** (76.0 s to 54.9 s) |
| Its three pairs | 1.314, 1.320, 1.321 | 1.389, 1.387, 1.379 |
| **A→B, the interposer alone** | B is 0.8% slower | no cost measured: B is 0.4% faster, inside A's own spread |
| Agreement with the stock results | all six pairs | all six pairs |

- **The builds are §1's:** A is the port's stock `vasp_ncl`, B has the same libraries behind libvmb with every route off, and C is linked with T's libvmb.
- **What the gain is measured against:** the port's stock link, OpenBLAS and Homebrew's FFTW. It is not a gain over the best fixed-library build. `vasp_ncl` has no such build here (§1's decision of 8 Dec 2026), and on `vasp_std` fixed libraries alone give part of A→T (RESULTS-v0.10 §7).
- **What it covers:** two small cells whose jobs take one to five minutes, on one machine, with three runs per build. Larger SOC cells are v0.11c's, and the repeat on the M3 Max (b4) has not run.

### Phase C's decision (b2)
- **C stays T, with no new route.** Phase B (§4) found no bottleneck that a route in libvmb would address. The time in the accelerated kernels is mostly FFT execution, which T already sends to ArmPL with the plan cache. The largest shares left over are not calls libvmb interposes: MPI on F1, and on W1 most likely ScaLAPACK's own matrix products.
- **No candidate route was proposed, so no replay was made.** #92's rule asks for one only of a new route.
- **It was recorded before b3.** §1's "C is T for every Part 2 run" was committed at 47c801e (17:45 UTC), and b3's first run started at 17:47 UTC, on the user's go.
- **#41's guard had run on `vasp_ncl`'s ZGEMM shapes** (§4): none faulted.

### The runs (`tools/chain11.zsh T-fe1 O-fe1 T-wse2 O-wse2`, stage 1 of Part 2)
- **Per system, two rotations of six runs:** A C C A A C for the gain (`Nt-<sys>-<i>-<A|C>`) and A B B A A B for the interposer's cost (`No-<sys>-<i>-<A|B>`). The pairs are runs 1 and 2, 4 and 3, 5 and 6.
- **All 24 runs completed the first time and reached `EDIFF`.** A shows no backend. B and C gave complete evidence on every rank and declared their configurations (§1).
- **The measure is the whole job,** from the runner's launch to its exit, as #92 fixed it. `LOOP+` and the time per SCF step are given beside it. The time per SCF step is the sum of a run's `LOOP` lines over its step count (`loop_s` over `scf_steps` in the runs file).
- **The energy logger, #92's optional step, was not run.**

### A→C: the gain

| System | A (s) | C (s) | A→C, the whole job | Pairs | On `LOOP+` | Per SCF step | SCF steps |
| --- | --- | --- | --- | --- | --- | --- | --- |
| F1 | 265.6 ± 0.9 | 201.5 ± 0.1 | **1.318×** | 1.314, 1.320, 1.321 | 1.323× | 1.325× | 47 in all six runs |
| W1 | 76.0 ± 0.5 | 54.9 ± 0.3 | **1.385×** | 1.389, 1.387, 1.379 | 1.396× | 1.404× | 24 in all six runs |

Times are the mean ± SD of three whole jobs.

- **#92's rule is met:** C is at least 3% faster in both run orders. The second pair of each rotation runs C first.
- **The three measures agree within 1.4%.** The whole job is the lowest, because it includes the time outside `LOOP+`, where C needs about 0.2 s more than A: 2.6 s against 2.4 s on F1, and 1.1 s against 0.9 s on W1.
- **Where the saving lands, by VASP's own timers** (each phase summed over a run's SCF steps, mean of three runs):

  | Phase | F1: A (s) | C (s) | A/C | Share of the saving | W1: A (s) | C (s) | A/C | Share of the saving |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | `EDDAV`, the eigensolver | 245.4 | 186.5 | 1.32 | 92% | 64.6 | 45.5 | 1.42 | 91% |
  | `CHARGE`, the charge density | 13.6 | 8.3 | 1.63 | 8% | 5.6 | 3.9 | 1.45 | 8% |
  | The rest of the loop | 2.3 | 2.4 | — | 0% | 3.1 | 2.9 | — | 1% |
  | The SCF loop | 261.3 | 197.2 | 1.325 | | 73.3 | 52.2 | 1.404 | |

  These are VASP's phases, not library calls. Which calls give the saving inside `EDDAV` was not measured: §4's profile is of C alone, and no profile of A was taken.
- **C's rank reports, per run:** on F1 the tiny DGEMV path served 43,350,272 calls and Accelerate's ZGEMM route none. On W1 the ZGEMM route served 248 calls and the tiny path none. The selected NEON FFTW served no plans on either system, with no fallbacks, as in Phase A.

### A→B: what the interposer costs
B passes every interposed call on to the library A uses, so A→B is the cost of the interposer itself.

| System | A (s) | B (s) | A/B, the whole job | Pairs | A/B per SCF step | Pairs, per step | SCF steps, A and B |
| --- | --- | --- | --- | --- | --- | --- | --- |
| F1 | 258.7 ± 6.9 | 260.8 ± 8.2 | 0.992 | 0.970, 1.012, 0.994 | 0.992 | 0.992, 0.990, 0.994 | 45, 45, 47 and 46, 44, 47 |
| W1 | 75.4 ± 0.5 | 75.0 ± 0.1 | 1.004 | 1.011, 1.001, 1.002 | 1.005 | 1.011, 1.002, 1.001 | 24 in all six runs |

A ratio below 1 means B is the slower one.

- **F1: B is 0.8% slower.**
  - **The whole-job pairs spread from 0.970 to 1.012 because the runs took different numbers of SCF steps,** 44 to 47, and not because of the interposer: A's own three runs took 45, 45 and 47. The SDs of 6.9 s and 8.2 s are the same effect.
  - **Per SCF step the three pairs agree:** B is 0.9%, 1.0% and 0.6% slower (5.617 ± 0.011 s against 5.572 ± 0.012 s per step). This reading was not in the plan. It is added because the step counts differ.
  - **The mean of the whole job is still a fair figure here,** because each build happened to run 137 steps in all.
  - **By VASP's timers,** of B's extra 2.1 s per run, 1.3 s is in `CHARGE` (10% more than A's) and 0.7 s in `EDDAV` (0.3% more).
  - **A likely reason, not tested:** a cost per call. B's own reports count about 40 million ZGEMM calls in an F1 run and 0.7 million in a W1 run, and C's reports add 43 million small DGEMV calls and 27 million FFT plan requests on F1 (§3).
- **W1: no cost measured.** B is 0.4% faster on the mean and ahead in all three pairs. That is inside A's own spread (an SD of 0.6%), most of which is A's first run.
- **#92's rule, within 1%, is met on the means and F1 sits at its limit.** The rule did not say whether the mean or each pair must meet it. Both systems' means do. F1's whole-job pairs do not (0.970 and 1.012), for the step counts above; per step its largest pair is 1.02% slower. The figure to carry forward is about 1% on a cell that makes tens of millions of small calls, and nothing measurable on W1.
- **Derived across the two rotations:** per SCF step C is 1.34× faster than B on F1 (5.617 s against 4.196 s), and A→C's 1.325× per step is that less the interposer's cost. A's own time per step agrees between its two rotations within 0.2% on F1 and 0.9% on W1.

### Agreement (`tools/check11.py`, §1's limits)
All 12 pairs are `CPU A/B consistent`, and their observables agree:

| | F1 | W1 | Limit |
| --- | --- | --- | --- |
| Energy, worst pair | 5.1e-7 eV/atom | identical to the printed digits | 1e-5 eV/atom |
| Forces | no difference (one atom) | identical | 1e-4 eV/Å |
| Stress, worst pair | 0.013 kB | identical | 0.1 kB |
| Moments, per Cartesian component | ≤ 2.1e-6 μB | 0.0000 μB in every run: non-magnetic | 0.001 μB |
| Eigenvalues | at Γ, worst 0.3 meV | at K, identical; the splitting is 0.4599 eV in every pair | 1 meV |

- **F1's SCF step count is not fixed.** It was 44 to 47 over the six runs of the overhead rotation and 47 in all six of the gain rotation. The converged results agree within the limits whatever the count.
- **The comparisons are the chain's own,** made on the Mac mini when each pair ended. The extracts read them from its check files and compare nothing again.

### The host
- **The Mac mini was not idle.** The snapshots at each run's start and end flag a background process above 30% of one core in 18 of the 24 runs: Spotlight's indexer (`mds_stores`), `mediaanalysisd`, `fileproviderd`, `cloudd` and `searchpartyd`, at 32–146% of one core.
- **They fall on both builds of every rotation.** Each build's three whole jobs still agree within an SD of 0.7% wherever the step count is the same. That is small beside A→C. It is the size of A→B, which is one more reason to read the interposer's cost as "about 1% or less" and not to a decimal.

### Still open in v0.11b
- **b4, the repeat on the M3 Max, has not run.** The figures above have one host until it does.
- **For the Mac mini, #92's list is otherwise done:** the profile (§4), the decision before b3, the guard on `vasp_ncl`'s ZGEMM shapes, and six timed pairs per system, every pair consistent.

## 6. v0.11c: the SOC size series (the Mac mini, 9–11 Dec 2026)
The data are `docs/data/v0.11c-runs.tsv`, `v0.11c-summary.tsv` and `v0.11c-observables.tsv`, with each timed run's `OUTCAR` and `OSZICAR` in `docs/data/outputs/v0.11c`. This is stage 3 of Part 2 (§1, #94): 30 timed runs, each the whole job to `EDIFF`, with nothing sampled. It asks whether §5's gain on a 1-atom and a 3-atom cell holds at larger sizes.

### In short

| Case | Atoms | k-mesh | A→C, the whole job | Its three pairs |
| --- | --- | --- | --- | --- |
| W1, monolayer WSe₂ (§5) | 3 | 12×12×1 | 1.385× | 1.389, 1.387, 1.379 |
| W2, 2×2×1 | 12 | 6×6×1 | **1.133×** (452.4 s to 399.2 s) | 1.148, 1.123, 1.129 |
| W3, 3×3×1 | 27 | 4×4×1 | **1.008×** (1832.1 s to 1818.4 s) | 1.023, 1.002, 0.998 |
| W4, 4×4×1 | 48 | 3×3×1 | **1.063×** (7076.5 s to 6654.7 s) | 1.065, 1.060, 1.066 |
| F1, bcc Fe (§5) | 1 | 24×24×24 | 1.318× | 1.314, 1.320, 1.321 |
| F16, Fe with SOC | 16 | 9×9×9 | **1.350×** (8016.8 s to 5936.8 s) | 1.350, 1.355, 1.345 |
| F16s, the same cell collinear on `vasp_std`, A→T | 16 | 9×9×9 | **1.351×** (279.1 s to 206.5 s) | 1.346, 1.356, 1.351 |

- **Fe keeps its gain at 16 atoms:** 1.350× with spin-orbit coupling on `vasp_ncl` and 1.351× collinear on `vasp_std`, against 1.318× on the 1-atom cell.
- **WSe₂'s gain falls with the size of the cell:** from 1.385× at 3 atoms to 1.133× at 12, 1.008× at 27 and 1.063× at 48.
  - On W3 no gain is measured: two of its three pairs are within 0.2% of 1, and one of them is below 1.
  - The fall is not monotonic. W4 gains more than W3, and these runs do not say why.
- **Every pair agrees with the stock results:** all 15 pairs, within §1's limits.
- **The builds are §1's:** A is the port's stock `vasp_ncl` and C is linked with T's libvmb, as in §5. F16s runs on `vasp_std`: the series' A, which has libvmb with every route off, against T.
- **What the gain is measured against:** the port's stock link, OpenBLAS and Homebrew's FFTW, as in §5. It is not a gain over the best fixed-library build.
- **What it covers:** PBE only, with spin-orbit coupling on four of the five cases; one machine; three runs per build. The repeat on the M3 Max has not run.
- **#94 set no pass rule for the gain.** It asked for the gain against size, which is the table above.

### The plan's rules, as met (§1, stage 3 of Part 2)
- **The sizing step ran first** (`chain11.zsh DZ`, from 21:36 UTC on 9 Dec 2026): one stock run and one C run per case, untimed; for F16s, one A and one T run.
  - No stock run passed the 3 h limit, so all five cases were kept, W4 included.
  - Their times set the timeouts and are not recorded here.
  - The outcome is written here after the timed runs, and not between the two steps: the chain went from one to the other in the same start.
- **#41's guard passed on the sizing runs' shapes before any timed run** (`tools/guard11.zsh`, one thread):
  - 3,509 distinct ZGEMM shapes, of which 652 reach Accelerate's route;
  - the self-check caught 3 of 3 deliberate over-reads;
  - 15,340 cases ran (operand guards on every shape, Guard Malloc on the routed ones), and none faulted.
- **The timed runs followed** (`chain11.zsh DT`, 06:42 UTC on 10 Dec to 09:57 UTC on 11 Dec 2026), in the order W2, W3, W4, F16, F16s: A C C A A C per case, with the pairs runs 1 and 2, 4 and 3, 5 and 6.
  - All 30 runs completed the first time and reached `EDIFF`. None was stopped by its timeout, and none was repeated.
  - The stock `vasp_ncl` shows no backend. C, T and F16s's A gave complete evidence on every rank and declared their configurations (§1).

### The runs

| Case | Cell | k-points | Bands | Plane waves at the largest k-point | FFT grid |
| --- | --- | --- | --- | --- | --- |
| W1 (§5) | 1×1×1, 3 atoms | 31 | 40 | 12,614 | 28×28×160 |
| W2 | 2×2×1, 12 atoms | 10 | 128 | 49,912 | 54×54×160 |
| W3 | 3×3×1, 27 atoms | 5 | 280 | 112,310 | 80×80×160 |
| W4 | 4×4×1, 48 atoms | 4 | 504 | 199,236 | 108×108×160 |
| F1 (§5) | primitive bcc, 1 atom | 1,814 | 24 | 840 | 20×20×20 |
| F16 | 2×2×2 conventional cells, 16 atoms | 105 | 312 | 12,710 | 48×48×48 |
| F16s | the same cell, collinear | 35 | 160 | 6,355 | 48×48×48 |

`vasp_ncl` counts both spinor components in its plane waves, so F16's 12,710 is twice F16s's 6,355. The settings are #45's in every case (PBE, 600 eV, `PREC = Accurate`, `ALGO = Normal`, `EDIFF = 1E-6`), and nothing is tuned per case.

### A→C: the gain against size

| Case | A (s) | C (s) | A→C, the whole job | Pairs | On `LOOP+` | Per SCF step | SCF steps |
| --- | --- | --- | --- | --- | --- | --- | --- |
| W2 | 452.4 ± 5.7 | 399.2 ± 0.6 | **1.133×** | 1.148, 1.123, 1.129 | 1.135× | 1.139× | 25 in all six runs |
| W3 | 1832.1 ± 17.3 | 1818.4 ± 7.7 | **1.008×** | 1.023, 1.002, 0.998 | 1.008× | 1.008× | 26 in all six runs |
| W4 | 7076.5 ± 42.2 | 6654.7 ± 41.6 | **1.063×** | 1.065, 1.060, 1.066 | 1.064× | 1.067× | 27 in all six runs |
| F16 | 8016.8 ± 29.4 | 5936.8 ± 5.7 | **1.350×** | 1.350, 1.355, 1.345 | 1.351× | 1.391× | 68 in A's three runs, 70 in C's |
| F16s (C is T) | 279.1 ± 0.9 | 206.5 ± 0.2 | **1.351×** | 1.346, 1.356, 1.351 | 1.357× | 1.355× | 16 in all six runs |

Times are the mean ± SD of three whole jobs. The whole job is the planned measure; `LOOP+` and the time per SCF step are beside it, as in §5.

- **The three measures agree within 0.6% on every case but F16.** The time outside `LOOP+` runs from 4 s on W2 and F16s to 42 s on W4. It is the same for both builds within 0.1 s, except on F16, where C needs 2.3 s less.
- **F16: C took two more SCF steps than A in every run,** 70 against 68.
  - So the whole job gains 1.350× while each step gains 1.391×.
  - The count is not fixed per build: the sizing runs took 69 steps on A and 68 on C. Three runs of each cannot say whether the two extra steps are C's or chance.
  - The whole job stays the headline, because that is what a user waits for. The energies agree to 5.1e-7 eV per atom whatever the count.
- **W3: no gain is measured.**
  - Its pairs are 1.023, 1.002 and 0.998, and the mean is 1.008×.
  - Added after the runs: in each WSe₂ case A's first run is the slowest of A's three, by 2.2% on W2, 1.6% on W3 and 1.0% on W4 over the mean of the other two. That lifts the first pair of each case. W3's second and third pairs together give 1.000.
  - The first pair is not dropped: the mean of all three is the figure. With a gain this small, the honest reading is "between nothing and 2%".
  - Why A's first run is slower was not measured. On Fe it is not (0.2% and 0.4% faster than the other two).
- **Where the saving lands, by VASP's own timers** (each phase summed over a run's SCF steps, mean of three runs):

  | Case | `EDDAV`: A (s) | C (s) | A/C | `CHARGE`: A (s) | C (s) | A/C | The SCF loop, A/C |
  | --- | --- | --- | --- | --- | --- | --- | --- |
  | W1 (§5) | 64.6 | 45.5 | 1.42 | 5.6 | 3.9 | 1.45 | 1.404 |
  | W2 | 394.6 | 346.2 | 1.14 | 27.2 | 23.1 | 1.18 | 1.139 |
  | W3 | 1637.1 | 1628.5 | 1.01 | 83.3 | 77.1 | 1.08 | 1.008 |
  | W4 | 6469.7 | 6085.6 | 1.06 | 202.2 | 168.9 | 1.20 | 1.067 |
  | F16 | 7566.1 | 5575.4 | 1.36 | 324.0 | 261.4 | 1.24 | 1.351 |
  | F16s | 249.5 | 184.1 | 1.36 | 9.1 | 6.2 | 1.47 | 1.355 |

  - `EDDAV`, the eigensolver, is 91–96% of A's SCF loop in the five new cases, so the whole follows it. `CHARGE` keeps a gain of 8–20% on the WSe₂ cells even where `EDDAV` keeps none.
  - F16's sums cover 68 steps on A and 70 on C.
  - These are VASP's phases, not library calls.

### Why WSe₂'s gain falls: what the runs show, and what they do not
None of this was a planned measure. It is read after the runs from C's rank reports, and from one profile that was not in §1's plan.

- **What C's rank reports count** (all 8 ranks, the second run of each case; T's reports for F16s):

  | Case | A→C | DGEMV calls | Sent to Accelerate | Left on OpenBLAS | ZGEMM calls | Sent to Accelerate |
  | --- | --- | --- | --- | --- | --- | --- |
  | W1 (§5) | 1.385× | 2,114,112 | all | none | 725,288 | 248 (0.03%) |
  | W2 | 1.133× | 8,805,120 | none | all | 761,680 | 52,120 (6.8%) |
  | W3 | 1.008× | 22,488,192 | none | all | 866,040 | 58,856 (6.8%) |
  | W4 | 1.063× | 59,068,416 | none | all | 1,283,280 | 86,533 (6.7%) |
  | F1 (§5) | 1.318× | 43,350,272 | all | none | 40,629,913 | none |
  | F16 | 1.350× | 751,688,704 | all | none | 48,467,496 | 479,920 (1.0%) |
  | F16s | 1.351× | 31,570,432 | all | none | 3,737,528 | 38,640 (1.0%) |

  - **T's DGEMV route is v0.8's:** a unit-stride DGEMV goes to Accelerate if its matrix is at most 1 MiB, and stays on OpenBLAS if it is larger. OpenBLAS is the library A uses.
  - **The cases divide on that line.** In the four that gain 1.32–1.39×, every DGEMV is under it. In W2, W3 and W4, every DGEMV is over it, so C runs them in the same library as A.
  - **The FFT library differs too.** T's selected NEON FFTW served every FFT plan on F16 and F16s (about 30.6 million and 1.15 million per run, no fallbacks). On W2–W4, as on W1 and F1, it served none, and the transforms went to ArmPL.
- **One profile of W3 on C** (`Np-wse2x3-Cp`, untimed, 14 Dec 2026):
  - **It was not in §1's plan.** It was agreed with the user on 10 Dec 2026, while Part 2 ran, queued to follow it, and not written into this file before it ran.
  - **How:** C-p once on W3, as §4's profiles, with one rank sampled for 240 s during the SCF steps. The profiling cost 1.6% on `LOOP+` against C's timed run. These are shares of a profile, not timings.

  | Share of each rank's time (libvmb's timers, the whole run) | W3 | W1 (§4) |
  | --- | --- | --- |
  | DGEMV | 30.0% | 3.5% |
  | FFT execution | 27.1% | 38% |
  | ZGEMM | 14.6% | 9.1% |
  | FFT planning | 0.01% | 0.25% |

  | Share of the sampled rank's busy samples (a 240 s window) | W3 |
  | --- | --- |
  | OpenBLAS `gemv` | 47% |
  | OpenBLAS `gemm` | 24% |
  | VASP's own code | 22.5% |

  - Of the sampled BLAS calls, 90,526 were in OpenBLAS and 202 in Accelerate.
  - The two tables differ because the sample is one rank over one window, and the timers cover every rank over the whole run.
- **A likely reading, not tested:** on the larger WSe₂ cells most of C's time is in calls that T leaves in the library A uses. On W3, DGEMV is 30% of each rank's time and all of it is on OpenBLAS, as are 93% of the ZGEMM calls. What C still changes there is the FFT library and the plan cache.
- **What the runs do not show:**
  - **That the DGEMV route is the cause.** No run used another route. The cases on the two sides of the line also differ in their plane-wave basis (W2–W4's are 4 to 16 times F16's and W1's), their k-points and their FFT library.
  - **Whether Accelerate would be faster for these calls on this machine.** The 1 MiB boundary was set on the M3 Max in v0.8, where large unit-stride DGEMVs on Accelerate were held back by their slowest rank (RESULTS-v0.8).
  - **Why W3 gains less than W4.** Only W3 has a profile, and A carries no timers, so A's shares are not known for any case.
- **§5's decision to keep C as T was made on F1 and W1,** where DGEMV is 1.5% and 3.5% of a rank's time (§4). At W3's size it is 30%. Phase B did not look at a cell this large.

### Beside the collinear size series
#94 asked for the gain against the number of atoms, beside v0.8's TiO₂ size series (PBE on `vasp_std`, A→T). All figures here are on `LOOP+`, the measure those series used.

| Series | Host | Gain on `LOOP+`, by atoms in the cell |
| --- | --- | --- |
| WSe₂, PBE with SOC, `vasp_ncl` (§5 and this section) | Mac mini | 3: 1.396×; 12: 1.135×; 27: 1.008×; 48: 1.064× |
| TiO₂, PBE, `vasp_std` (v0.9b, `docs/data/v0.9b-summary.tsv`) | Mac mini | 12: 1.560×; 48: 1.113×; 108: 1.052× |
| TiO₂, PBE, `vasp_std` (v0.8e, `docs/data/v0.8e-summary.tsv`) | M3 Max | 12: 1.393×; 48: 1.059× |
| Fe, PBE with SOC, `vasp_ncl` (§5 and this section) | Mac mini | 1: 1.323×; 16: 1.351× |

- **Both semiconductor series lose most of their PBE gain by a few tens of atoms,** on either executable. At 48 atoms the two are close, 1.064× with SOC and 1.113× for TiO₂, on different materials and cells. At 27 atoms the SOC series is lower than at either neighbouring size.
- **Fe does not follow the atom count.** Its 16-atom cell keeps the gain of the 1-atom cell.
- **A reading added after the runs:** the plane-wave basis orders the cases better than the atom count does. F16's basis is the size of W1's (12,710 and 12,614 plane waves), and both gain about 1.35–1.39×. W2–W4's are 4 to 16 times larger, and they gain 1.01–1.13×. This is seven cases of two materials, not a fit.

### Consistency across sizes (#94's checks; reported, not a gate)
- **Energy per atom, WSe₂:** −7.471948 eV (W1), −7.471962 (W2), −7.471974 (W3) and −7.471991 (W4).
  - The supercells lie 14, 26 and 43 μeV per atom below W1.
  - They are not identical, though the k-meshes fold W1's exactly. A likely reason, not tested: the FFT grids are VASP's defaults for each cell, 54, 80 and 108 points along the in-plane axes, and not 2, 3 and 4 times W1's 28. v0.8's TiO₂ series fixed its grids as multiples.
- **Band edges, WSe₂:** the same in all four cells to the printed 0.1 meV. The highest occupied level is −1.2500 eV, the lowest empty one 0.1047 eV and the gap 1.3547 eV.
- **The splitting row, WSe₂** (the energy between the two highest occupied bands at the k-point that K folds to; §1 called it an agreement check and not the K splitting itself):
  - A and C agree on it to the printed digits in all nine pairs, which is what #94 required.
  - Its value is 0.4599 eV on W2, as on W1; 0.0000 eV on W3, where K and K′ both fold to Γ and the two highest bands are the two valleys' maxima; and 0.4287 eV on W4, where other folded bands lie between the spin-split pair.
  - Added after the runs: W1's lower spin-split level at K, −1.7099 eV, which is 0.4599 eV below the band maximum, is present at that k-point in each supercell (band 103 on W2, bands 231 and 232 on W3, band 412 on W4). So the K splitting itself is reproduced at every size.
- **Fe:** F16 gives −8.281527 eV and 2.2327 μB per atom (A's runs), against F1's −8.280498 eV and 2.2413 μB.
  - That is 1.0 meV and 0.009 μB per atom apart.
  - It is not an exact check: F16's 9×9×9 mesh is near F1's k-point density but does not fold F1's 24×24×24.
  - F16s, without spin-orbit coupling, gives −8.263209 eV and 2.2336 μB per atom.

### Agreement (`tools/check11.py`, §1's limits)
All 15 pairs are `CPU A/B consistent`, and their observables agree:

| | W2, W3, W4 | F16 | F16s | Limit |
| --- | --- | --- | --- | --- |
| Energy, worst pair | identical to the printed digits | 5.1e-7 eV/atom | identical | 1e-5 eV/atom |
| Forces, worst pair | 1e-6 eV/Å on W2; identical on W3 and W4 | identical | identical | 1e-4 eV/Å |
| Stress, worst pair | identical | 0.0077 kB | 2e-5 kB | 0.1 kB |
| Moments | 0.0000 μB in every run: non-magnetic | each site identical; the total within 8.0e-6 μB | identical | 0.001 μB |
| Gaps and band edges | identical | identical | identical | 1 meV |
| Eigenvalues at the case's k-point | identical | at Γ, worst 0.1 meV | not compared (the collinear path) | 1 meV |

- **The comparisons are the chain's own,** made on the Mac mini when each pair ended. The extracts read them from its check files and compare nothing again.
- **F16s uses the collinear path** of `compare_observables.py`: the gaps and edges per spin channel, the total moment and each site's moment.

### The host
- **The Mac mini was not idle,** as in §5. The snapshots at each run's start and end flag a background process above 30% of one core in 21 of the 30 runs: Spotlight (`mds_stores`, `corespotlightd`), `mediaanalysisd`, `cloudd` and `fileproviderd`, at 32–163% of one core.
- **They fall on both builds of every case.** Each build's three whole jobs agree within an SD of 1.3% for A on W2 and 0.9% for A on W3, most of it A's first run, and about 0.6% or less elsewhere.
- **That spread is small beside the gains on W2, W4 and Fe, and it is the size of W3's.** W3's figure should be read as no measurable gain, and not to a decimal.

### Still open in v0.11c
- **The repeat on the M3 Max has not run** (§1; its sizing step began there on 14 Dec 2026). The figures above have one host until it does, and #94 stays open for it.
- **Why the larger WSe₂ cells gain less is not tested.** The counters and W3's profile point at DGEMV left on OpenBLAS. A run of one of these cells with another DGEMV route would test it, and none has been made or planned here.
- **Only W3 has a profile,** and it is of C alone.
- **F16's two extra SCF steps on C** are seen in three runs of each build and are not explained.

## 7. v0.11d: HSE06 on `vasp_ncl` without SOC, the validity step (the Mac mini, 11 Dec 2026)
The data are `docs/data/v0.11d-validity.tsv` and `v0.11d-validity-steps.tsv`. This is stage 5 of Part 2 (§1, #95's e2). It was to put a hybrid on the spinor code path, after a check that such a run is valid. The check failed, so there is no timing result.

### In short
- **No timed run was made, and v0.11d makes no timing claim.** #95's rule was that the timed pairs need the validity check to pass, and it did not.
- **Why it failed:** the stock `vasp_ncl` did not reach `EDIFF` on the case within the 200 SCF steps allowed. The same case on `vasp_std` converged in 21.
- **This is stock VASP, not the interposer.** Both validity runs are A. The stock `vasp_ncl` has no libvmb linked, and `vasp_std`'s A has every route off. C never ran on this case.

| | `vasp_std` (`ISPIN = 2`) | `vasp_ncl` (`LNONCOLLINEAR`, no SOC) | Difference | #95's limit |
| --- | --- | --- | --- | --- |
| SCF steps | 21, converged | 200, not converged | | |
| Energy | −132.764781 eV | −132.765237 eV | 0.033 meV per atom | 1 meV per atom |
| Moments of the two tetrahedral Co | +2.648 and −2.648 μB | +2.649 and −2.649 μB, along z | 0.001 μB | 0.01 μB per site |
| Gap | 3.2128 eV | 3.2059 eV | 6.9 meV | 10 meV |

- **The `vasp_ncl` column is read after the run, at its last step.** It lies inside all three limits. That is not a pass:
  - the limits were set for two converged runs, and the chain compared nothing once one of them had not converged;
  - e2's timed measure is the whole job to convergence, and on this input the stock `vasp_ncl` does not get there.
- **What stays unexamined:** a hybrid on the spinor code path. #95 stays open.

### The plan's rules, as applied
- **The validity step ran before any timed run** (`chain11.zsh E2V`, 11 Dec 2026): the case once on `vasp_std` and once on the stock `vasp_ncl`, each from scratch. Both runs are untimed, and no time of theirs is recorded.
- **The case is §1's:** Co₃O₄ (`c14`, 14 atoms, antiferromagnetic on its two tetrahedral Co) at a Γ-centred 2×2×2 mesh, HSE06, `NELM = 200`.
  - `vasp_ncl` runs it with `LNONCOLLINEAR`, no `LSORBIT`, the starting moments along z and 128 bands.
  - `vasp_std` runs it with `ISPIN = 2` and 64 bands.
- **§1's limits were three numbers and a time:** 1 meV per atom in the energy, 0.01 μB in each site's moment, 10 meV in the gap, and 5 h for the `vasp_ncl` run.
  - **§1 did not say what happens if a validity run does not converge.** The chain's step treats that as a fail and compares nothing. That reading is kept here: a run that has not converged meets no limit.
  - **The 5 h limit is not what stopped the run.** It ended at `NELM`.
- **The chain then skipped the timed pairs** (`E2T`), as its rule says, and went on to stage 6.
- **This record is written after the step,** on 14 Dec 2026. #95 asked for the validity check to be recorded before any timed e2 run, and no timed e2 run exists.

### What the `vasp_ncl` run did

| SCF step | `vasp_std`: energy (eV) | `dE` | `d eps` | `rms` | `vasp_ncl`: energy (eV) | `dE` | `d eps` | `rms` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 5 | −155.360025 | 2.4e3 | −4.5e0 | 8.8e0 | −155.164564 | 2.4e3 | −5.0e0 | 8.9e0 |
| 8 | −132.758952 | 4.9e-1 | −3.8e-1 | 3.0e0 | −132.738868 | 5.2e-1 | −3.7e-1 | 3.1e0 |
| 10 | −132.769760 | −7.6e-3 | −2.3e-2 | 8.7e-1 | −132.769333 | −7.4e-3 | −2.5e-2 | 9.1e-1 |
| 12 | −132.764678 | −2.2e-4 | −1.4e-3 | 1.9e-1 | −132.765092 | −4.0e-4 | −3.4e-3 | 2.2e-1 |
| 13 | −132.764652 | 2.5e-5 | −1.6e-4 | 4.6e-2 | −132.765232 | −1.4e-4 | −2.0e-3 | 8.3e-2 |
| 16 | −132.764754 | −2.9e-5 | −4.2e-6 | 6.6e-3 | −132.765246 | −1.6e-5 | −2.0e-3 | 7.0e-2 |
| 21, `vasp_std`'s last | −132.764781 | −9.5e-7 | −7.4e-8 | 7.9e-4 | −132.765270 | −1.5e-6 | −2.0e-3 | 6.9e-2 |
| 50 | — | — | — | — | −132.765266 | 6.0e-7 | −2.0e-3 | 6.9e-2 |
| 100 | — | — | — | — | −132.765245 | 3.2e-7 | −2.0e-3 | 6.9e-2 |
| 150 | — | — | — | — | −132.765237 | −4.5e-7 | −2.0e-3 | 6.9e-2 |
| 200, `vasp_ncl`'s last | — | — | — | — | −132.765237 | −1.0e-6 | −2.0e-3 | 6.9e-2 |

`dE` is the energy's change from the step before, `d eps` the change of the band-structure energy and `rms` the eigensolver's residual, as `OSZICAR` prints them (energies in eV). Every step of both runs is in `v0.11d-validity-steps.tsv`.

- **The two runs go together for about 12 steps.** Then `vasp_std` converges: its residual falls from 0.19 at step 12 to 7.9e-4 at step 21.
- **`vasp_ncl` stalls from step 13:**
  - `d eps` stays between −2.10e-3 and −1.97e-3 eV at every step from 13 to 200. `EDIFF` is 1e-6 eV.
  - The residual stays at 0.069–0.070 from step 16.
  - The eigensolver does the same work at each step, 1,024 Hamiltonian applications at every step from 16.
  - The charge-density residual stays at 0.010 from step 22.
- **The energy itself is nearly still.**
  - From step 22 its change is below 1e-6 eV at 177 of the 179 steps, and never above 1.1e-6 eV.
  - It rose by 34 μeV between step 21 and the last ten steps, and stayed within 1.1 μeV over steps 150 to 200.
- **VASP ends the SCF loop when both changes are below `EDIFF`.** The energy's is. The band-structure energy's stays three orders of magnitude above it.
- **VASP printed no warning,** in `OUTCAR` or on its standard output and error.

### The last state against `vasp_std` (read after the run; not the planned check)
- **Energy:** `vasp_ncl` is 0.46 meV lower in all, 0.033 meV per atom. The offset is not something that grew over the 200 steps: it was 0.58 meV at step 13 and 0.49 meV from step 16 to step 21.
- **Moments:** the same pattern in both. The four octahedral Co are at 0.000 μB, the two tetrahedral Co at ±2.648 μB (`vasp_std`) and ±2.649 μB (`vasp_ncl`), and the O at ±0.031 μB. On `vasp_ncl` every site's x and y components are 0.000 μB, so the moments stay along z.
- **Band edges:** the highest occupied level is 2.1 meV higher on `vasp_ncl` (5.0081 against 5.0060 eV) and the lowest empty one 4.8 meV lower (8.2140 against 8.2188 eV), so the gap is 6.9 meV smaller.
- **k-points:** `vasp_std` reduces the mesh to 3 k-points and `vasp_ncl` to 4.

### What is not known
- **Why the run stalls.** Nothing was done to find out. No second `vasp_ncl` run was made, with another algorithm, mixing, start or number of steps.
- **Whether VASP's known issue 116 plays a part.** §1 chose this case to be outside its two stated conditions: there is no `LSORBIT`, and every k-point of a Γ-centred 2×2×2 mesh is its own inverse. The run gives no evidence either way.
- **Whether another input would converge.** The port's runner refuses noncollinear restarts, so a run cannot start from `vasp_std`'s orbitals.
- **Anything about libvmb on a `vasp_ncl` hybrid.** C did not run on this case.

### Still open in v0.11d
- **#95 stays open for a retry.** It needs an input on which the stock `vasp_ncl` converges. That choice is the user's and is not made here.
- **Without a retry,** v0.11's summary (v0.11e) reports e2 as not measured, with this section as the reason.

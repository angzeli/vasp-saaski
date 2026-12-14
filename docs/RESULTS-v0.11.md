# v0.11 results: `vasp_ncl`

**Status: the plan and setup (§1) were written on 8 Dec 2026, before any run. The smoke tests passed on both hosts, and the preflight is done (§2): the user chose F1's 24×24×24 and W1's 12×12×1 meshes on 9 Dec 2026, and the inputs are frozen. Phase A ran on the Mac mini on 9 Dec 2026 (§3): every check passes, after a correction to the library check's rule for C made on the user's decision. v0.11b's profile (§4) and timed pairs (§5) ran there the same day: on the whole job C is 1.32× faster than the stock `vasp_ncl` on F1 and 1.39× on W1, and the interposer alone costs 0.8% on F1 and nothing measurable on W1. Their repeat on the M3 Max has not run.**

v0.11 qualifies the third executable, `vasp_ncl`, with the backend (#45): PBE with spin-orbit coupling on ferromagnetic bcc Fe (F1) and monolayer 1H-WSe₂ (W1). Its exit gate (#86) is #45's Phase A, the correctness checks.

| Stage | Purpose | Host | Tracking |
| --- | --- | --- | --- |
| v0.11a | Phase A: `vasp_ncl` linked with the backend gives the stock results (done, §2–§3) | both, then the Mac mini | #45 §3 and §6; the gate, #86 |
| v0.11b | Phases B and C, the timed pairs and the interposer's overhead on F1 and W1 (done on the Mac mini, §4–§5; the MacBook repeat has not run) | Mac mini; MacBook repeat | #92 |
| v0.11c | An SOC size series, with its collinear Fe partner on `vasp_std` | Mac mini; MacBook repeat | #94 |
| v0.11d | HSE06 on `vasp_ncl` without SOC | Mac mini | #95 |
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

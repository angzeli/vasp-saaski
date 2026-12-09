# v0.11 results: `vasp_ncl`, and three runs carried over from v0.10a

**Status: the plan and setup (§1) were written on 8 Dec 2026, before any run. The smoke tests passed on both hosts, and the preflight is done (§2): the user chose F1's 24×24×24 and W1's 12×12×1 meshes on 9 Dec 2026, and the inputs are frozen. Phase A ran on the Mac mini on 9 Dec 2026 (§3): every check passes, after a correction to the library check's rule for C made on the user's decision.**

v0.11 qualifies the third executable, `vasp_ncl`, with the backend (#45): PBE with spin-orbit coupling on ferromagnetic bcc Fe (F1) and monolayer 1H-WSe₂ (W1). Its exit gate (#86) is #45's Phase A, the correctness checks. Three runs deferred from v0.10a (#86's note of 8 Dec 2026) are also v0.11's; they are outside the gate.

| Stage | Purpose | Host | Tracking |
| --- | --- | --- | --- |
| v0.11a | Phase A: `vasp_ncl` linked with the backend gives the stock results (done, §2–§3) | both, then the Mac mini | #45 §3 and §6; the gate, #86 |
| v0.11b | Phases B and C, the timed pairs and the interposer's overhead on F1 and W1 | Mac mini; MacBook repeat | #92 |
| v0.11c | Three runs deferred from v0.10a (D1–D3) | MacBook (D1), Mac mini (D2, D3) | #93 |
| v0.11d | An SOC size series, and a metal on `vasp_std` | Mac mini | #94 |
| v0.11e | Hybrids beyond HSE06: PBE0 on `vasp_std`, HSE06 on `vasp_ncl` without SOC | Mac mini | #95 |
| v0.11f | A second held-out converged HSE06 prediction | Mac mini | #96 |
| v0.11g | What a referee will ask: the strided DGEMV signature, concurrency, T's parts over a direct link, each build's best KPAR, and VASP's fftlib | both (replays); Mac mini (VASP) | #98 |
| v0.11h | The summary, the data export and the v0.11.0 release | — | #97 |

The stages after v0.11a were set by the user on 9 Dec 2026, after the gate. v0.11d–f were added to strengthen the manuscript: SOC at realistic sizes and a metal on `vasp_std`, a second hybrid, and a second prospective test of #81's model. v0.11g, added the same day, takes the questions the manuscript leaves open: what in the strided DGEMV signature makes OpenBLAS slow, why Accelerate slows when eight processes call it at once, how T's gain over a direct link divides among its parts, whether the comparison holds at each build's best KPAR, and how SAASKI's plan cache compares with VASP's own, fftlib. Each stage's detailed plan is written here before its runs.

**Renamed 9 Dec 2026, by the user:** the summary and release were v0.11g until now, so earlier commit messages and issue comments that say "v0.11g" mean the release, now v0.11h (#97). The new v0.11g is #98.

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
- **If it doesn't,** v0.11 stops there and #45 moves to a follow-up (#86's rule).
- **The timed pairs follow on the gate's host,** the Mac mini, once Phase C has settled C.

### D1–D3: the three runs deferred from v0.10a (`tools/chain11d.zsh`)
They follow from v0.10a's a6 and a7 (RESULTS-v0.10 §5) and are listed in #86's note of 8 Dec 2026. They are separate from #45 and from the gate. T is unchanged.

| | Question | Host | Builds | Runs | Estimate |
| --- | --- | --- | --- | --- | --- |
| **D1** | Does a7's gain hold on the M3 Max? | MacBook | T_d against T, `vasp_gam` | `g331g` and `v331`: PBE single point, then HSE06 fixed work; A B B A A B each (A = T_d) | about 3.5 h |
| **D2** | Does v0.8a's DGEMV rule still help on the M5 Pro? | Mac mini | T_d-std against T, `vasp_std` | `g331s`: PBE, then HSE06 fixed work; A B B A A B each | about 2.7 h |
| **D3** | The converged gain over the fastest fixed build on `b12` | Mac mini | `ac-armpl` against T, `vasp_std` | `b12` at 8×8×4, converged HSE06, the whole job; A B B A A B (A = `ac-armpl`) | about 36 h |

- **T_d** is T with every DGEMV on Accelerate: libvmb at T's commit with T's build defaults and `DGEMV_ROUTE_DEFAULT=0`.
  - **For `vasp_gam` (D1)** it is a7's executable (`7128728e…`), used as it is: manifest `v11g-td` on the MacBook. The library rebuilt for D2, relinked into `vasp_gam`, reproduces it byte for byte.
  - **For `vasp_std` (D2)** it is new (`tools/prep11d.zsh`, `51c5e113…`, manifest `v11-td`), linked by T's route with the macOS 27.0 SDK. It differs from T's `vasp_std` in 349 bytes.
  - a7's `vasp_gam` executable records the macOS 26 SDK's library versions and T's records 27.0's, as in a7. That is header data, not code.
- **D3 needs no build:** the Mac mini has `v10-ac-armpl` and `v09-t`.
- **Labels:** `D1-<sys>-<pbe|hse>-<i>-<D|T>`, `D2-g331s-<pbe|hse>-<i>-<D|T>` and `D3-b12k884-<i>-<F|T>` (F is `ac-armpl`, as in a6's rows).
- **The chain is v0.10's** (`tools/chain10.zsh`, a7's edition), with its checks, its crash rule (RESULTS-v0.10 §1) and its timeouts. A step runs only on its own host. After each step, each pair's `compare_runs.py` verdict is printed.
- **Inputs and restart files:** v0.8's cases (checked against its `INPUTS.sha256`) and its WAVECAR donors.
- **Not decided:** whether any default changes. T_d was built after a2's results, on the cases it was then tested on. A changed default would need a test fixed in advance on cases it wasn't found on.

### The Mac mini's remaining runs: Part 1 and Part 2 (the user, 9 Dec 2026, before their runs)
Every remaining Mac mini run of v0.11 goes in two starts.
- **Part 1** is #92's Phase B profile and #41's guard.
- **Then the user decides Phase C.**
- **Part 2** is everything else, in one detached chain (`tools/run11all.zsh`).

The MacBook's runs (D1, and #92's repeat on the M3 Max) are not part of either.

**Part 2's stages, in order.** Each stage is independent: one that stops is recorded, and the next starts.

| Stage | Issue | Runs | Rule within the stage |
| --- | --- | --- | --- |
| 1 | #92 | F1, W1: A C C A A C (the gain) and A B B A A B (the interposer's cost), n = 3 each | — |
| 2 | #93 D2 | T_d-std against T, `g331s`, PBE then HSE06 fixed work, n = 3 each | — |
| 3 | #94 | Sizing: one stock and one C run per case, untimed; then #41's guard on their shapes; then A C C A A C per kept case | a case whose stock run exceeds 3 h is dropped; a guard fault stops the timed runs |
| 4 | #95 e1 | PBE0 on `b12`, the series' A against T, fixed work from `W-b12`, n = 3 | — |
| 5 | #95 e2 | The validity runs, then A C C A A C on `vasp_ncl` | the timed runs need the validity check's PASS |
| 6 | #96 | NiO: sizing, b1–b3, the prediction posted on #96, b5 | the T converged runs need the post confirmed on #96 within 24 h |
| 7 | #93 D3 | `ac-armpl` against T, `b12` at 8×8×4, converged, n = 3 | — |

**The cases of stages 3–6,** built by `tools/build_inputs11.py` and `tools/build_inputs11f.py`:
- **#94, with #45's settings:**
  - WSe₂ supercells of W1: 2×2×1 (12 atoms, 6×6×1), 3×3×1 (27 atoms, 4×4×1) and 4×4×1 (48 atoms, 3×3×1). Their meshes fold W1's exactly; K folds to K′, Γ and K. The "splitting" checked there is between the two highest occupied bands at that k-point, an agreement check rather than the K splitting itself.
  - Fe: 16 atoms, 2×2×2 conventional cells, at 9×9×9, PBE+SOC on `vasp_ncl`; and the same cell collinear on `vasp_std`, the series' A against T.
- **#95:**
  - **e1:** `b12-k664-hse-fw` with `HFSCREEN = 0`.
  - **e2:** Co₃O₄ (`c14`, antiferromagnetic) at Γ-centred 2×2×2, HSE06 from scratch (`NELM` 200; the runner refuses noncollinear restarts). It runs on `vasp_ncl` without SOC (`LNONCOLLINEAR`, moments along z, `NBANDS` 128) and on `vasp_std` (`ISPIN` 2, `NBANDS` 64).
  - **e2's validity limits:** energy 1 meV per atom, each site's moment 0.01 μB, gap 10 meV. If they aren't met, or the `vasp_ncl` run exceeds 5 h, e2 makes no timed run.
  - **Why the check:** VASP's known issue 116 (open since 6.6.0) concerns `vasp_ncl` hybrids with `LSORBIT`, or with k-point sets not closed under k → −k. e2 uses neither, which is why the check comes first.
- **#96:** NiO, rock salt from COD 4329325 (Malingowski et al., *Inorg. Chem.* 51, 6096 (2012), doi:10.1021/ic202715c; a = 4.1771 Å), in its antiferromagnetic AFM-II rhombohedral 4-atom cell.
  - **Starting moments:** Ni ±2 μB.
  - **Settings:** v0.8's settings and roles, with the `Ni_pv` and `O` potentials.
  - **Mesh:** Γ-centred 4×4×4 or 6×6×6, chosen by v0.10b's rule (the larger whose projected A converged run is 2–5 h).
  - **The rest is #83's, unchanged:** #81's model, and T unretuned. The 5% separation check is reported, not a stop.

**C is T for every Part 2 run.** Timeouts are 3× each case's sizing or preflight run, at least 600 s; D2's and D3's are v0.10's. The checks are §1's and Phase A's.

### v0.11g: the questions the manuscript leaves open (#98; the plan's outline, 9 Dec 2026, before its runs)
Four questions a referee will ask, which none of v0.11a–f measures, and a fifth: VASP ships its own FFTW plan cache, fftlib (Wende, Marsman and Steinke, CUG 2016), which no build here has used. #98 holds each part's full plan.

| Part | Question | Hosts | Runs | Decision rule, fixed before the runs |
| --- | --- | --- | --- | --- |
| g1 | What in the strided DGEMV signature makes OpenBLAS slow | both | Replay, no VASP. The augmentation DGEMVs (324×9 and 324×25, trans N and T), `incx` and `incy` 1 or 2 and `beta` zero or one, on OpenBLAS, Accelerate and libvmb's kernel, at 1 and 8 processes, in cache | A factor is the cause if changing it alone from `vasp_gam`'s signature gives at least 80% of the log-ratio between the two signatures on OpenBLAS |
| g2 | Why Accelerate slows when eight processes call it at once | both | Replay, no VASP. v0.9c's calibration classes at 1, 2, 4, 6 and 8 processes, warm and cold | Aggregate throughput "plateaus" or "grows", by thresholds the user fixes before the runs (#98 proposes them) |
| g3 | How T's gain over `ac-armpl` divides among its parts | Mac mini | `b12` HSE06 fixed work: rungs `ac-armpl`, libvmb with the plan cache and the tiny-DGEMV path off, the same with the cache on, and T. Each adjacent pair A B B A A B | The three steps' product must reproduce a6's 1.276× within 2% (v0.10's drift bound), or the division is reported as not closed |
| g4 | Whether the comparison holds at each build's best KPAR | Mac mini | `b12` HSE06 fixed work, KPAR 1, 2, 4 and 8 for A, `ac-armpl` and T; then T against each, A B B A A B, at each build's fastest KPAR | None: the KPAR = 1 comparison stays as it is, and best-against-best is reported beside it |
| g5 | How SAASKI's plan cache compares with VASP's fftlib | MacBook (build), Mac mini (runs) | A bounded feasibility step (build with fftlib, changing only `makefile.include`; show plan reuse; agreement with A); then that build against its twin and against T, on `b12` and `g331g` HSE06 fixed work | Step 1 passes or stops with its reason; the fftlib build is a reference only |

- **g3's R1/R0 is not the interposer alone.** Below the ZGEMM shape rule, and for every BLAS or LAPACK routine libvmb doesn't interpose, the libvmb rungs call OpenBLAS where `ac-armpl` calls Accelerate (§1 of RESULTS-v0.10). That step is reported with those counts.
- **No replay runs on a host while a timed chain runs there.** g1 and g2 run on the Mac mini after Part 2, or on the MacBook when it is idle. g3–g5 follow Part 2 on the Mac mini.
- **The rest as everywhere:** none of it is part of #86's gate; T's defaults don't change; pairs are A B B A A B, n = 3, one VASP run at a time, nothing rerun, with every agreement check of §1.
- **Machine time on the Mac mini after Part 2:** about 1.5–2 days. The estimates and their sources are in #98.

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

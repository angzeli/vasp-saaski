# v0.8 results: the material series on the MacBook

**Status: complete, released as v0.8.0.** Stages v0.8a (§2.1, 18 Nov 2026), v0.8b (§2.2,
19 Nov 2026), v0.8c (§2.3, 19 Nov 2026), v0.8d (§2.4, 20 Nov 2026), v0.8e (§2.5, 22 Nov
2026), v0.8f (§2.6, 23 Nov 2026) and v0.8g (§2.7, 23–29 Nov 2026). v0.8e, the series, ran
its step 0 and both blocks (72 runs, 20–22 Nov 2026), with `b12` PBE run again on a quiet
host. Its configuration is T (§2.4). `s331`'s pair moved to v0.8g on 23 Nov 2026, with the
converged headliners (#30). **§3 is the summary of v0.8.** The plan and
every amendment below were fixed before the runs they govern. Tracking: #31.

**Stages.** v0.8 runs in seven stages, each with its own PR into `main` (three decided
18 Nov 2026; v0.8c and v0.8d added 19 Nov 2026; v0.8f added 21 Nov 2026; v0.8g added
22 Nov 2026). Stages aren't tagged; the one release is **v0.8.0**, at the end of v0.8g.

| Stage | Purpose | Tracking |
| --- | --- | --- |
| v0.8a | The frozen v0.7 configuration on the first systems, the diagnosis, and the DGEMV stride route (#39) | #42, PR #34 |
| v0.8b | `vasp_gam` keeps its FFT gain: real-to-complex plans cached (#40) | #43, PR #46 |
| v0.8c | The FFT library chosen per transform kind and grid, so `vasp_gam` gains from its FFTs | #47, PR #49 |
| v0.8d | A fast path for the tiny DGEMV calls of the exchange augmentation, and three checks of the setup | #48; code and plan in PR #49, results in PR #50 |
| v0.8e | The complete series on the final configuration (#27–#29) | #44, PR #51 |
| v0.8f | The GPU route on the 48- and 108-atom cells, a check of the layout at NCORE 4, r2SCAN on four systems, and an attribution ladder from A to T | #61, PR #64 |
| v0.8g | The converged headliners (#30), `s331`'s pair, the v0.8 summary, and the v0.8.0 release | #65, PR #67 |

**Added 21 Nov 2026: v0.8f (#61).** It runs after v0.8e's remaining runs, and neither of
its checks can change T. The v0.8.0 release moves to its end, so the tag in §1's list for
"the end of v0.8e" now comes at the end of v0.8f. Nothing else in v0.8e changes. v0.8f's
plan goes into §1 as an amendment before any of its runs.

**Changed 22 Nov 2026, by the user, before any v0.8f run: v0.8f grows, and runs before
`s331`.**
- **Two parts added:** r2SCAN single points on four systems, and an attribution ladder:
  one `c14` HSE06 run per stage, A to T, in one session. Neither can change T.
- **The order:** v0.8f now runs before v0.8e's `s331` pair, which comes back after it.
  v0.8e's PR (#51) stays open for `s331`, and v0.8f has its own PR, stacked on it.

**Added 22 Nov 2026, by the user, before any converged run: v0.8g (#65), the last stage.**
- **The converged headliners (#30)** move to it from v0.8e, and the v0.8.0 release from
  the end of v0.8f. The tag in §1's list for "the end of v0.8e" now comes at the end of
  v0.8g.
- **The rule for choosing them** (§1, the v0.8e amendment of 19 Nov 2026) is unchanged.
  v0.8g's own amendment re-projects their costs from the measured series before any run.
- **The headliners, chosen by the user on 23 Nov 2026,** after v0.8f and before `s331`'s
  pair and any converged run: `b12` at 8×8×4 and `v331`.
  - **`b12`** is the top of the fixed-work range (2.82× on HSE06). It is v0.7's deferred E1
    case, compares directly with v0.6's T1, and replaces v0.7's projected converged figure
    with a measured one.
  - **`v331`** is the low end (1.22×), on the `vasp_gam` path that large defect cells use.
    It also gives the converged gap state and Ti³⁺ moments.
  - **Together they bracket the series,** so the headline is a range, not the best case.
- **The order:** v0.8f, then v0.8e's `s331` pair, then v0.8g.

**Changed 23 Nov 2026, by the user, after v0.8f's runs: `s331`'s pair moves to v0.8g.**
- **What moves:** the pair (at least one A B pair, agreed 21 Nov 2026), the decision §1
  left to the end of v0.8e (its amendment of 19 Nov 2026), and the census item that waits
  for its runs (the ScaLAPACK sample at 504 bands). v0.8g's own amendment records the
  pair's plan before it runs.
- **Why:** so that v0.8e's and v0.8f's PRs (#51, #64) can merge before v0.8g's long runs.
- **v0.8e is complete without it:** the series' six other systems, n = 3 each (§2.5).
- **The order is now:** v0.8f, then v0.8g.

**Renamed 19 Nov 2026, before any of its runs:** the series stage was first planned as
v0.8c, then as v0.8d, and is now v0.8e. Text written before that date (the v0.8b
amendment in §1, and §2.1 and §2.2) says "v0.8c" for it.

v0.8 benchmarks the configuration v0.7 froze ([RESULTS-v0.7.md](RESULTS-v0.7.md)
§6.2), unchanged, against the v0.5 OpenBLAS start. The systems are TiO2 at three
sizes, the 108-atom cell at the Γ point with and without an oxygen vacancy, and
Co3O4. The case(s) that best carry the manuscript are then run to convergence. Same
host and toolchain as v0.7 (MacBook Pro M3 Max, macOS 27.2). v0.9 repeats the
series on the M5 Pro Mac mini (#12).

## 1. Plan (fixed 17 Nov 2026)

### Conditions

| | Condition | `vasp_std` manifest | `vasp_gam` manifest |
| --- | --- | --- | --- |
| **A** | the v0.5 OpenBLAS start: libvmb `8cfb4a4` with everything off, OpenBLAS 0.3.34, Homebrew FFTW 3.3.11 | `v06a-off` (`ff922c51…`) | `v08g-off` (`ee4044ab…`) |
| **B** | the frozen v0.7 configuration (§6.2 of v0.7) | `v07r` (`03de9c3b…`) | `v08g-v07r` (`939d209c…`) |

- **The two `vasp_gam` builds are new** and relinked from the port's `build/gam`
  objects by the same route as their `vasp_std` counterparts:
  - `v08g-v07r` uses `v07r`'s `libvmb.a` (`fbc0194a…`), ArmPL shim and ArmPL library.
  - `v08g-off` uses libvmb rebuilt at `8cfb4a4`, with `v06a-off`'s source digest
    (`64c36006…`), defaults (all off) and relink script (`7b12f9ae…`). Its archive
    digest (`07a52550…`) differs from `v06a-off`'s (`64852a0b…`) only because `ar`
    records time stamps.
- `scripts/make-binary-manifest.py --variant gam` writes these manifests. The runner
  checks the variant against `--binary`.
- **The FFTW plan cache wraps `dfftw_plan_dft_3d_` only.** `vasp_gam`'s
  real-to-complex plans are not cached, so B may gain less on gam than on std. The
  ArmPL shim covers every FFTW symbol both builds reference.

### Cases

Inputs are generated by the workspace's `tools/build_inputs08.py` from the v0.4–v0.7
anatase cell (12 atoms, Ti_pv + O) and v0.4's conventional Co3O4 cell (56 atoms,
Co + O, a = 8.065 Å, u = 0.388, not relaxed further). The generated files are
listed in `cases/INPUTS.sha256` (`762ebfb9…`, 104 files). Common settings, as in
v0.4–v0.7: PBE, ENCUT 600, PREC Accurate, LREAL .FALSE., LASPH, LMAXMIX 4,
ALGO Normal, EDIFF 1e-6, ISMEAR 0, SIGMA 0.05.

| System | Step | Cell | Atoms | k-points | Binary | Spin | NBANDS | Issue |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `b12` | 1 | anatase bulk | 12 | 6×6×4 | std | off | 56 | #27 |
| `s221` | 2 | 2×2×1 | 48 | 3×3×4 | std | off | 224 | #27 |
| `s331` | 3 | 3×3×1 | 108 | 2×2×4 | std | off | 504 | #27 |
| `g331s`, `g331g` | 4 | 3×3×1 | 108 | Γ | std, gam | on, MAGMOM 0, ISYM 0 | 504 | #28 |
| `v331` | 5 | 3×3×1, one O vacancy | 107 | Γ | gam | on, ISYM 0 | 504 | #28 |
| `c14` | 6 | Co3O4 primitive | 14 | 4×4×4 | std | on, AFM | 64 | #29 |

- **Exact folding (#27).** The FFT grids are set to multiples of the 12-atom cell's
  30×30×80 (fine 60×60×160), and the Γ-centred meshes fold from 6×6×4, so the PBE
  energies per atom of steps 1–3 must agree. NBANDS scales with the cell.
- **The vacancy (#28).** The O closest to the cell centre is removed. Its two
  equatorial Ti neighbours (1.95 Å) start with 1 μB each, the apical Ti (2.01 Å)
  and all other sites with 0.
  - **Geometry:** relaxed with PBE+U (Dudarev, U = 4.2 eV on Ti 3d), fixed cell,
    EDIFFG −0.02 eV/Å, on B with `vasp_gam`.
  - **Starting state:** a PBE+U single point on the relaxed geometry writes the
    WAVECAR. Every HSE06 run of the vacancy, A and B alike, restarts from it, so both
    start in the same localised state. The timed PBE single points are plain PBE.
- **Co3O4 (#29).** The fcc primitive cell holds 4 octahedral Co (start 0), 2
  tetrahedral Co (start +3 and −3 μB, one on each AFM sublattice) and 8 O. A 4×4×4
  Γ-centred mesh.
- **Run settings:** 8 ranks, NCORE 1, KPAR 1 for every case, as in v0.4–v0.7.
  Recorded, not tuned.

### Run list

`tools/series08.zsh` runs every chain through `tools/launch.sh` (memory gate, no
other VASP running, never retried). Long chains run detached in their own process
session.

1. **P, the probes** (B only, untimed; cheapest first: b12, c14, g331s, g331g,
   v331, s221, s331). Per system:
   - W, a PBE run that writes the WAVECAR every HSE06 run of that system restarts from;
   - P, an HSE06 run of 1 SCF step plus forces.

   For v331, the PBE+U relaxation and the PBE+U single point come first.
2. **Timeouts and budget from the probes.** Per system, the projected B fixed-work
   time is 2 × the SCF step + the rest of P's run. The A time is projected as 2.7 × B
   on HSE06 (v0.7's TiO2 factor) and 1.4 × B on PBE. `tools/timeouts08.txt` gets
   2 × the projected A time for each. The series chains refuse to start without it.
3. **S1–S3, the fixed-work series.** Per system: the PBE single point, then HSE06
   fixed work (2 SCF steps + forces, restarted from W), each A B B A A B in one
   session, so n = 3 per condition.
4. **#30, converged runs,** chosen from S1–S3 and added to the run list here before
   they start.

**Amended 17 Nov 2026, before any v0.8 run.**
- **Probes only where they decide something.** The probes set timeouts and feed the
  budget rule, which only bears on the expensive systems. So only `s221`, `s331` and
  `c14` are probed (`P-<sys>`). `b12` and the Γ systems (`g331s`, `g331g`, `v331`)
  run their precursor alone (`W-<sys>`; for v331 also the PBE+U relaxation).
- **Their timeouts come from estimates:** about 3× the estimated A run, so they only
  stop a hung run (`tools/timeouts08.txt`).

  | System | PBE timeout | HSE06 timeout | Estimated A run (PBE / HSE06) |
  | --- | --- | --- | --- |
  | `b12` | 600 s | 14,400 s | ≈0.5 min / ≈1.3 h |
  | `g331s`, `g331g`, `v331` | 7,200 s | 14,400 s | ≤ ≈30 min / ≤ ≈1.5 h |

- **First block:**
  1. **Untimed:** the precursors `W-b12 W-g331s W-g331g W-v331`, the last including
     `R-v331`. Estimated at 1.5–5 h, almost all of it the relaxation.
  2. **Timed:** `S-b12 S-g331s S-g331g S-v331`, in that order, in one quiet session.
     Estimated at 14–16 h. The least certain systems come last, so an overrun can be
     stopped at a system boundary.

  No gate, threshold or measure changes.

**Amended 17 Nov 2026, during the untimed block, before any timed run.**
- **The vacancy's total moment is fixed at 2 μB** (`NUPDOWN = 2`, a spin triplet:
  two Ti³⁺) in every vacancy input: the relaxation, the PBE+U single point, PBE and
  HSE06.
  - The first relaxation (free moment, kept as `superseded/R-v331-free-moment`, 2
    ionic steps) lost the moment during its first SCF cycle (2 → 0 μB). Every site
    ended at 0 μB, a non-magnetic state with no Ti³⁺ moments to compare.
  - The perfect 3×3×1 cell keeps a free moment, so steps 4 and 5 differ by the
    vacancy and this setting.
- **The relaxation uses EDIFF = 1e-5** (forces still to 0.02 eV/Å). It is untimed and
  only supplies the geometry. Every timed run keeps EDIFF = 1e-6.

**Amended 17 Nov 2026, before any timed run: the ZGEMM rule question (#37) comes first
for the `vasp_std` systems.**
- **Why:** with the default NSIM (4) and 8 band groups, the Davidson block is n = 8,
  below the shape route's n ≥ 24. The precursors on B routed 1.8% (`W-b12`) and 1.5%
  (`W-g331s`) of their ZGEMM calls. If the rule changed after the std runs, they would
  all have to be redone. NSIM is not changed: it is an input setting tuned to one
  system.
- **Not affected:** `vasp_gam` makes no ZGEMM calls (0 in `W-g331g`, `W-v331`,
  `P-g331g`). It does that work with DGEMM, which B sends to Accelerate whatever its
  shape. So `g331g` and `v331` run now, under any outcome.
- **The replay** (`tools/plans08.py`, `tools/replay08.py`, no VASP):
  - **Shapes:** the four Davidson families from the v0.4 TiO2 census, scaled by
    NBANDS and plane waves per rank (36 shapes in all):
    - `ORTH1` C,N NB×n×P;
    - `EDDAV` N,N P×n×NB;
    - the subspace shapes, C,N (n·it)×n×P and N,N P×n×(n·it), with it = 2 and 4.
  - **Sizes:** `b12` (NB 56, P 592) as the control, `s221` (224, 2,363) and `g331`
    (504, 5,277).
  - **Runs:** OpenBLAS against Accelerate, warm and cold, in mirrored order, with 1
    and then 8 processes. Each step waits up to 10 min for a quiet host, then runs
    marked exploratory.
  - **n = 16**, the Mac mini's block with 16 ranks, is recorded for v0.9 but decides
    nothing here.
- **Decision rule, fixed before the replay:**
  - **Candidate:** a family at the `s221` and `g331` sizes with n = 8, if Accelerate
    is at least 1.1× faster per call than OpenBLAS with 8 processes, warm and cold, by
    both the median and the slowest replica.
  - **No candidate:** the rule stays (#37 item 3, not worth it on the M3 Max), and
    `b12` and `g331s` run on `v07r`.
  - **A candidate:** a widened rule that routes only those classes and none of the
    `b12` control shapes. It must then pass #21's VASP gate (TiO2 PBE single point no
    slower, 3 pairs) and ships as a new configuration. The std systems then run on it.
    The gam results stand, since they made no ZGEMM calls.
- **One smoke test** (1 process, 3 repeats, busy host) checked that the tool runs.
  Its numbers decide nothing.
- **First night** (`tools/night08a.zsh`, started 17 Nov 2026):
  1. The replay.
  2. The gate, applied automatically by `tools/gate08.py` on the 8-process replay.
  3. **No candidate:** `S-g331s S-b12 S-g331g S-v331` on `v07r`, in that order, about
     20–25 h in all. The most expensive and least predictable system goes first, so an
     overrun past the 12:30 window falls on `v331`, the cheapest to redo.
     **A candidate or incomplete data:** only `S-g331g S-v331`.

**Budget rule.** The fixed-work series was estimated at about 125 h of quiet
machine time. If the probes project more than 1.5× that (about 190 h), step 3
(`s331`) is dropped first, since step 4 still gives a 108-atom point. Any further
cut is recorded here with its reason before the runs.

### Measures

- **Time:** VASP's `LOOP+` for fixed work, as in v0.7, with whole-job elapsed time
  beside it. Converged runs (#30) are timed whole-job, launch to exit.
- **Speedup:** mean A over mean B for each system and functional. The three
  adjacent-pair ratios (runs 1/2, 4/3, 5/6) give the spread, and each condition's
  mean and standard deviation are reported.

### Agreement, fixed before the runs

| Check | Tool | Threshold |
| --- | --- | --- |
| Every A/B pair | `scripts/compare_runs.py` (`--fixed-work` for HSE06) | `CPU A/B consistent`: \|ΔTOTEN\|/N ≤ 1e-5 eV/atom, plus its force and stress checks |
| Band edges and gap, per spin and overall | `scripts/compare_observables.py pair` | ≤ 1 meV |
| Total and site moments (spin cases) | `scripts/compare_observables.py pair` | ≤ 0.001 μB |
| PBE energy per atom across steps 1–3 (B runs) | `scripts/compare_observables.py fold` | ≤ 1e-5 eV/atom |

For the vacancy, the gap-state energy is the highest occupied level, and the Ti³⁺
moments are those of the sites that carry them. If A and B end in different
localised states, that is reported as a finding, with both states.

### Census items

- **Step 3 (`s331`, about 500 bands):** the routed ZGEMM count and share from B's
  rank reports. ScaLAPACK's share is sampled on one B run, as in v0.5. An
  `LSCALAPACK = .FALSE.` pair is considered only if it is above 1%.
- **Co3O4:** the routed ZGEMM count and share from B's rank reports.

### Host rules

- One VASP run at a time, memory gate (normal pressure, at least 20% free).
- Host load is recorded before and after each run. Runs that overlap other activity
  are flagged in the analysis, not dropped.
- Timed runs write no WAVECAR or CHGCAR.
- **Run outputs are written outside iCloud** (amended 17 Nov 2026, before any timed
  run), to `~/vasp-runs/v0.8`. After each run ends, and before the next starts, the
  chain copies it to an external disk (`/Volumes/Scratch/vasp-saaski/vasp-metal-gpu-v0.8/runs`).
  The executables, inputs and libraries stay on the iCloud-synced Desktop: the reviewed
  manifests pin their paths, and they are only read during a run.

**Amended 18 Nov 2026, after the first night and before any B′ run: the B′ gates (#39).**
- **Builds,** all from commit `23edc89`, ArmPL FFT, plan cache, ZGEMM shape route:

  | Build | DGEMV | DGEMM | Manifests |
  | --- | --- | --- | --- |
  | B′ | stride route | Accelerate | `v08s1`, `v08s1g` |
  | B″ | stride route | OpenBLAS | `v08s2`, `v08s2g` |

  The stride route: DGEMV with `incx` or `incy` ≠ 1 to Accelerate, unit stride to
  OpenBLAS (#39, from the boundary replay).
- **Gates** (`tools/gates08.zsh`, one session, every pair `CPU A/B consistent`):

  | Gate | Case | Order | Passes when |
  | --- | --- | --- | --- |
  | G1 | `g331s` PBE | A B P P B A A B P | B′ no slower than A, and faster than `v07r` |
  | G2 | `b12` PBE | B P P B B P | B′ no slower than `v07r` |
  | G3 | `b12` HSE06 fixed work | B P P B B P | B′ no slower than `v07r` |
  | G4 | `g331g` PBE and HSE06 (gam, DGEMM-heavy) | P Q Q P P Q | see below |

  - **G4's rule:** DGEMM moves to OpenBLAS (B″) only if B″ is at least 3% faster
    than B′ in every pair of both. Otherwise it stays on Accelerate.
  - "No slower" uses #21's 3% band in every pair.
- **If G2 fails:** at 12 atoms the projector tables fit in cache. The candidate fix
  is a size threshold on top of the stride rule, decided by its own replay and gates
  and recorded here first.

**Amended 18 Nov 2026, after G1 and G2 and before any B‴ run.**
- **G1 passes, G2 fails:**
  - **G1** (`g331s` PBE): B′ is 1.02–1.05× faster than A and 1.34–1.41× faster than
    `v07r`, in every block.
  - **G2** (`b12` PBE): B′ is 3.3–4.1% slower than `v07r`, against the 3% limit.
- **B‴ = B′ plus a size threshold** (`stride+small`, commit `7f124e8`, manifests
  `v08s3`, `v08s3g`): unit-stride DGEMV whose matrix is at most 1 MiB also goes to
  Accelerate. That covers every 12-atom projector table (Ti 0.68 MB, O 0.30 MB) and
  none of the 48- or 108-atom ones (Ti 2.7–6.1 MB).
- **Its gates** (`tools/gates08.zsh`, every pair `CPU A/B consistent`):
  - **G2b** (`b12` PBE, B R R B B R): B‴ no slower than `v07r` in every pair.
  - **G1s** (`g331s` PBE spot-check, P R): B‴ within 3% of B′, and its route counts
    show no small unit-stride calls on the projector tables.
- G3 (`b12` HSE06) then runs on B‴ against `v07r`. G4 moves to v0.8b: DGEMM stays on
  Accelerate, as in v0.7, until it's decided.

**Amended 18 Nov 2026, stage v0.8b, before any v0.8b VASP run: the gam plan cache (#40),
G4, and v0.8c's probes.**
- **Which plans:** `vasp_gam`'s FFTW calls, from its source (`fftw.F`, `fft_base.F`).
  The 108-atom cell uses serial 3D FFTs for the orbitals and the exact exchange (OUTCAR).
  Those go through `FFTBRC_PLAN`, which plans an `FFTW_ESTIMATE` r2c or c2r 3D plan in
  place, executes it once and destroys it, on every transform. The batched and 1D plans
  (`FFTBRC_PLAN_MPI`, the parallel charge FFTs) run far less often and stay uncached.
- **The cache change** (commit `46ee3ba`): `dfftw_plan_dft_r2c_3d_` and
  `dfftw_plan_dft_c2r_3d_` are cached as `dfftw_plan_dft_3d_` is. The rank report counts
  hits and misses per kind. Bit-identical to fresh plans on FFTW and on ArmPL, on the
  108-atom grids, in place, with new arrays and through `dfftw_execute_`.
- **Standalone gate, passed before any VASP run** (`tools/fftgate08b.zsh`; 8 replicas on
  ArmPL, rounds P C C P, medians of 16 replica runs). Gate: planned per call over planned
  once, per transform, at least 1.1 for every shape:

  | Shape | Planned per call (µs) | Planned once (µs) | Ratio |
  | --- | --- | --- | --- |
  | orbitals, r2c 90×90×80 | 1,944 | 1,641 | 1.19 |
  | orbitals, c2r 90×90×80 | 3,180 | 2,775 | 1.15 |
  | exact exchange, r2c 70×70×60 | 869 | 636 | 1.37 |
  | exact exchange, c2r 70×70×60 | 1,156 | 862 | 1.34 |

  Every shape passing is stronger than #40's census-weighted figure, whatever the weights.
- **Builds** (ArmPL FFT, ZGEMM shape route, DGEMV `stride+small`, as B‴):

  | Build | Plan cache | DGEMM | Manifests |
  | --- | --- | --- | --- |
  | R = B‴ (v0.8a) | 3D complex plans | Accelerate | `v08s3`, `v08s3g` |
  | C | also r2c/c2r 3D plans | Accelerate | `v08b1`, `v08b1g` |
  | D | as C | OpenBLAS | `v08b2g` |

- **Gates** (`tools/night08b.zsh`, one session, in this order, every pair
  `CPU A/B consistent`, "no slower" = within 3% in every pair):

  | Step | Case | Order | Passes when |
  | --- | --- | --- | --- |
  | G4p | `g331g` PBE | A C D D C A A C D | G4's PBE half (below); also reports C against A on gam PBE |
  | F1 | `g331g` HSE06 fixed work | A R C C R A A R C | C no slower than A, and faster than R |
  | F2 | `v331` HSE06 fixed work | A R C C R A A R C | as F1 |
  | F3 | `b12` HSE06 fixed work | R C C R R C | C no slower than R |
  | F3p | `b12` PBE | R C C R R C | C no slower than R |
  | G4h | `g331g` HSE06 fixed work | C D D C C D | G4's HSE06 half |

  - **#40 passes** when F1 to F3p all pass. C then replaces B‴ as the configuration, and
    the gam cases are re-measured on it in v0.8c. Otherwise B‴ stays, and the result
    and its cause are recorded in #40.
  - **G4's rule, unchanged:** DGEMM moves to OpenBLAS (D) only if D is at least 3% faster
    than C in every pair of G4p and G4h. Otherwise it stays on Accelerate. G4 now runs
    on C, not on B′ and B″, so it tests the build that ships.
  - **The chain stops** at the first gam C or D run with no real-to-complex cache hits
    in its rank report.
- **v0.8c's probes, run at the end of the same chain:** `W-<sys>` (the PBE precursor)
  and `P-<sys>` (HSE06, 1 SCF step plus forces) for `s221`, `s331` and `c14`, with
  `series08.zsh`'s timeouts. They run on R (B‴), not on `v07r` as first planned: R is
  v0.8a's configuration, and on std C plans exactly as R does. The probes only time the
  cases, for v0.8c's budget rule, so G4's outcome moves them by a few percent at most.

**Amended 19 Nov 2026, stage v0.8e (recorded as v0.8c, renamed twice the same day), before
any of its runs: the run list, the budget rule applied, and a fold criterion without the
Ewald term.** The `s331`, fold-check and chain decisions were taken with the user on
19 Nov 2026.

- **B is the configuration v0.8d ends with:** C (§2.2), with the FFT library choice and
  the tiny-DGEMV fast path where each passes its gates. The manifests and the declaration below are C's (std
  `v08b1`, gam `v08b1g`, commit `46ee3ba`); they are replaced here, before the runs, if
  v0.8c or v0.8d changes the configuration. A is unchanged.
  - **What every B run must declare:** `accelerate true+kinds libarmpl_lp64.dylib
    n>=24,m>=32,k>=56 stride+small/accelerate`.
  - **On gam,** every B run must also show real-to-complex cache hits.
  - **A run that fails either** stops its system's step.
- **Run list:** per system, the PBE single point, then HSE06 fixed work (2 SCF steps plus
  forces). Each is A B B A A B, n = 3 per condition, in one session.
  - **Restarts:** every HSE06 run restarts from the system's existing precursor. Those
    are `W-b12`, `W-g331s`, `W-g331g` and `W-v331` from v0.8a, and `W-s221` and `W-c14`
    from v0.8b. A and B restart from the same file.
  - **Labels:** `Se-<sys>-<pbe|hse>-<i>-<A|B>`.
  - **The chain:** `tools/series08.zsh S-b12 S-g331s S-g331g S-v331 S-c14 S-s221`, one
    detached chain in two parts run back to back. The systems with measured times come
    first, `s221` last.
  - **The runner's preflight** (`--dry-run`) passed for all 24 launches, with manifests,
    inputs and restart donors checked.
- **Projected cost,** by §1's rule (A = 2.7× B on HSE06 and 1.4× B on PBE), with
  measured times where a system has already run:

  | System | PBE, 6 runs | HSE06 fixed work, 6 runs |
  | --- | --- | --- |
  | `b12` | 2 min | 6.0 h |
  | `g331s` | 1.6 h | 2.5 h |
  | `g331g` | 0.7 h | 1.2 h |
  | `v331` | 0.8 h | 1.2 h |
  | `c14` | 3 min | 3.6 h |
  | `s221` | 0.6 h | 42 h |

  That's about 18 h before `s221` starts, and about 60 h in all.
- **The budget rule, applied.** With `s331` (PBE 7.8 h; HSE06 211–278 h, projected from
  `s221`'s probe), the series projects to about 280–350 h. That is above the rule's
  190 h, so step 3 (`s331`) is dropped first.
  - **Dropped for now, not ruled out:** at the end of v0.8e, whether at least one set of
    its runs (one A B B A A B set) fits is decided, and recorded here before it runs.
  - **Without it,** the series is about 60 h, inside the 125 h estimate.
- **Fold check, a criterion added before any v0.8e run.**
  - **The original criterion is kept and reported:** TOTEN per atom across steps 1–3
    within 1e-5 eV/atom. v0.8b's precursors fail it (§2.2), almost entirely through
    VASP's Ewald term.
  - **Added:** TOTEN − TEWEN per atom within 1e-5 eV/atom
    (`compare_observables.py fold --without-ewald`), with each run's signed difference in
    TEWEN per atom reported beside it.
  - **Which runs:** every B PBE run of `s221` against the first B PBE run of `b12`.
  - **The 108-atom point,** with `s331` dropped, is its precursor `W-s331`. That ran on R,
    which plans and computes std as C does (F3, F3p and the pair checks in §2.2). It is
    labelled as such.
  - **Not an independent test:** the added criterion was chosen after v0.8b's precursors
    showed the Ewald difference, and those precursors pass it (residuals +1.8e-7 eV/atom).
    v0.8e's B runs are the first it is applied to.
- **Agreement otherwise unchanged:**
  - `compare_runs.py` on every A/B pair (`--fixed-work` for HSE06);
  - `compare_observables.py pair` on every A/B pair: gaps and edges within 1 meV, moments
    within 0.001 μB;
  - the vacancy's states and Co3O4's tetrahedral, octahedral and total moments, as fixed
    above.
- **Census items:**
  - **`s331`'s routed ZGEMM count and share** at 504 bands come from `W-s331`'s rank
    reports, since R routes ZGEMM as C does. Its ScaLAPACK sample waits for `s331`'s runs.
  - **Co3O4's routed ZGEMM share** comes from its B runs.
- **Timeouts** (`tools/timeouts08.txt`, by §1's rule: twice the projected A run, at least
  600 s):
  - `s221`: 900 s (PBE) and 73,800 s (HSE06);
  - `c14`: 600 s and 6,300 s;
  - the other systems as amended on 17 Nov.
- **Measures** as fixed: `LOOP+`, with mean ± SD per condition and the three
  adjacent-pair ratios, and elapsed time beside them. The per-run extract is versioned
  in `docs/data/`, as for v0.8b.
- **Converged headliners (#30): the rule is unchanged.** They are chosen from the series'
  results and recorded here before they run. Rough costs for n = 3 per condition, from
  the probes and the fixed-work times, with 15–40 SCF steps assumed:

  | Candidate | Rough cost |
  | --- | --- |
  | `b12` at 8×8×4 | about 61 h |
  | `c14` | about 21–43 h |
  | `v331` | about 6–12 h |
  | `s221` and larger | 270 h or more |
- **The end of v0.8e:**
  - the v0.8 summary (speedup against size, functional and code path, with spread) and
    the agreement tables;
  - the README and CHANGELOG, and #10 updated;
  - the v0.8.0 tag.

  If #30 doesn't pick `b12`, v0.7's converged figure stays labelled as a projection, as
  fixed.

**Amended 19 Nov 2026, stage v0.8c, before any v0.8c VASP run: the FFT library selection
(#47), its gates and the census.**

- **Why.** After v0.8b, `vasp_gam` HSE06 is level with A (§2.2). Homebrew's FFTW 3.3.11
  has no NEON codelets; v0.7's NEON build of the same version has them.
- **Replays, with no VASP** (`bench/fftw_replay`; 8 processes at once, 64 buffers in
  turn; candidates picked on the refill-before data and judged on the refill-after
  data; each criterion fixed in its script before its run). Per-rank FFT time relative
  to C (ArmPL, cached), with `g331g` HSE06's transform counts:

  | Replay | Candidate | Exchange shapes | Orbital shapes | Its verdict |
  | --- | --- | --- | --- | --- |
  | `fftdir08c` | ArmPL for r2c, Homebrew FFTW PATIENT for c2r | 0.76× | 0.73× | worth building |
  | `fftneon08c` | NEON FFTW PATIENT for both | 0.65× | 0.58× | worth adopting (0.84× and 0.78× of the row above) |

  - **`fftstd08c`, `vasp_std`'s complex 3D transforms** on the eight grids of the
    series' std systems, both signs: ArmPL is faster on six grids. NEON FFTW PATIENT is
    faster at 48×48×60 (0.70× of ArmPL; `s221`'s exchange grid) and at 48×48×48 (0.83×;
    `c14`'s orbital grid). The two signs behave alike. Its verdict: worth building.
- **The change** (commit `80f199c`): the plan cache takes the listed problems (plan kind
  and grid) from a second FFTW library's wisdom, with `FFTW_PATIENT | FFTW_WISDOM_ONLY`.
  - Plans are never measured at run time, so every rank and run uses the same plan.
  - A listed problem the wisdom lacks falls back to the linked library and is counted.
  - Everything not listed is unchanged.
  - The rank report declares it (`fft_select`), and `scripts/vmb_evidence.py` checks it.
- **This machine's selection** (`fft-select/select-m3max-v1.txt`, sha256 `670a6eea…`):
  - **Library:** NEON FFTW 3.3.11, v0.7's build for the M3 (sha256 `9e5c7058…`).
  - **Wisdom:** the PATIENT wisdom the replays above timed (sha256 `0ab7f93f…`).
  - **Problems:** `dft_r2c_3d` and `dft_c2r_3d` at 90×90×80 and 70×70×60; `dft_3d` at
    48×48×60 and 48×48×48.
- **Standalone checks, passed before any VASP run:**
  - `make test` passes every suite.
  - `make test-armpl` with the NEON library selected: selected transforms are
    bit-identical to that library's own wisdom plans, through `dfftw_execute_` and the
    new-array executes.
  - The production libvmb with ArmPL linked: the six problems are served with 0
    fallbacks, 24×24×60 stays on ArmPL, and round trips agree to 1e-14.
- **Builds:**

  | Build | Configuration | Manifests |
  | --- | --- | --- |
  | A | the v0.5 OpenBLAS start | `v06a-off`, `v08g-off` |
  | C | v0.8b's configuration | `v08b1`, `v08b1g` |
  | S | C plus the selection | `v08c1`, `v08c1g` |
  | SP | S with profiling, for the census | `v08c1gp` |

- **Steps and gates** (`tools/night08c.zsh`, one session, in this order; "no slower" =
  within 3% in every pair):

  | Step | Case | Order | Passes when |
  | --- | --- | --- | --- |
  | S0 | `g331g` HSE06 fixed work, then PBE, on SP | one run each, untimed | smoke and census (below) |
  | H1 | `g331g` HSE06 fixed work (gam) | A C S S C A A C S | S at least 3% faster than C in every block, and no slower than A |
  | H2 | `v331` HSE06 fixed work (gam) | A C S S C A A C S | as H1 |
  | P1 | `g331g` PBE (gam) | C S S C C S | S no slower than C |
  | B12 | `b12` PBE, then HSE06 fixed work (std; none of its grids is listed) | C S S C C S, then C S | S no slower than C |
  | C14 | `c14` PBE, then HSE06 fixed work (std; its 48×48×48 grid is listed) | C S S C C S each | S no slower than C |
  | PS | `s221` HSE06 probe on S (`Pc-s221`), against `P-s221` on R | one run | not a gate |

  - **#47 passes on `vasp_gam`** when H1, H2, P1 and B12 pass. S then replaces C for
    v0.8d (#48) and, unless v0.8d changes it again, for v0.8e (`v08c1`, `v08c1g`).
  - **The complex-grid entries stay** when C14 also passes. If it fails, they leave the
    selection file, which is relinked before v0.8e. The gam gates then stand, because
    `vasp_gam` plans no complex 3D transform (0 `dft_3d` requests in every gam rank
    report). B12 stands too, because none of its grids is listed.
  - **Every pair** must be `CPU A/B consistent`, with gaps, edges and moments within the
    tolerances fixed above. C and S use different FFT plans, so they aren't expected to
    be bit-identical.
  - **Every S run** must declare the selection's digest and 0 fallbacks. The selected
    library must serve requests on `g331g`, `v331`, `c14` and `s221`, and none on `b12`.
  - **Stop rules.** The chain ends when an S or SP run breaks the rule above, or when
    H1's gate fails (`tools/gate08c.py`).
  - **A shorter run** is a prefix of these steps. Steps left out are recorded as not run.
  - **B12's HSE06 control is one pair:** `b12`'s plans never reach the selected library.
    If that pair differs by more than 1%, two more pairs are run before v0.8e.
- **Census (S0, untimed, profiling build).** Read from the profiles, to decide whether a
  second change is worth a replay:
  - **DGEMV:** the sizes of `vasp_gam`'s small unit-stride calls (51.7 million per rank
    on HSE06, all to Accelerate under the 1 MiB rule, which was calibrated on 12-atom
    tables of 0.3–0.7 MB).
  - **DGEMM:** its shapes.
  - **FFT:** the plan kinds and grids with their counts, for the real exchange-to-orbital
    weights, and whether any uncached kind matters.
  - Any route change that follows gets its own replay and gates, recorded here first.
- **PS** informs v0.8e's `s221` projection: its exchange grid is the 48×48×60 one.
- **Expectation, not a gate:** at face value the replays imply `vasp_gam` HSE06 14–19%
  faster, if FFTs are about 45% of C's run. Replay-to-VASP carry-over has been mixed
  (§2.2), so 8–18% is the working estimate.

**Amended 19 Nov 2026, stage v0.8d, before its replays and before any v0.8d VASP run: the
tiny DGEMV fast path (#48), its replay criterion, its gates, and three checks of the
setup.** The session was approved by the user on 19 Nov 2026 to start by itself after
v0.8c's chain, between about 23:45 and 10:00 UTC, on the conditions below.

- **Why.** HSE06's exchange augmentation (`DLLMM_KERNEL`, `RHOLM_KERNEL`) calls DGEMV on
  324×9 and 324×25 matrices:
  - **`vasp_std`:** 330,946,560 calls per rank on `b12` (C, §2.2's F3), with
    `incx = incy = 2`.
  - **`vasp_gam`:** 51.7 million per rank on `g331g`, with unit stride (v0.8c's census).
  - **v0.8a's replay** (8 processes, matrices in cache): Accelerate takes 0.73 and 1.16 µs
    on the strided non-transposed calls, against 0.22 and 0.44 µs at unit stride. The
    transposed ones take 0.45 and 1.10 µs strided, 0.45 and 0.80 µs at unit stride.
  - **Estimate, not a measurement:** with `b12`'s call counts those replay times come to
    about 270 s per rank, 14% of its 1,950 s HSE06 run. The strided calls haven't been
    timed inside VASP.
- **The change** (commit `26f3b09`): `VMB_DGEMV_TINY=off|destride|kernel-strided|kernel`,
  off by default.
  - **What it serves:** a call bound for Accelerate with at most 16,384 matrix elements,
    trans N or T, increments 1 or 2 and a non-zero alpha.
  - **`destride`:** gather a strided call, run Accelerate's unit-stride DGEMV, scatter.
  - **`kernel-strided`, `kernel`:** a NEON kernel, for strided calls only or for
    unit-stride ones too.
  - **Tests, passed:** 8,329 exact-arithmetic cases per mode, each bit-identical to a
    reference loop, with guards on every element DGEMV may not write.
- **Replay 1, the variant** (`tools/tinyreplay08d.zsh`, no VASP):
  - **Setup:** the eight shapes (N and T, 324×9 and 324×25, strided and unit) through
    libvmb's own `dgemv_`, 8 replicas, rounds O D K K D O (off, destride, kernel), with
    the matrix in cache ("warm") and rotating through a 16 MB pool ("cold").
  - **Weights:** VASP's call mix, the same on std and gam: N 324×9 47.1%, N 324×25
    23.6%, T 324×9 19.5%, T 324×25 9.8%. W is the weighted time per call.
  - **Strided:** the candidate is D or K, whichever has the lower W warm. It passes when
    W / W(off) ≤ 0.70 warm and ≤ 1.00 cold.
  - **Unit:** K passes when W(K) / W(off) ≤ 0.85 warm and ≤ 1.00 cold.
  - **Mode for build T:**
    - strided fails: none, and the path isn't built in;
    - strided passes with D: `destride`;
    - strided passes with K: `kernel` if unit passes, else `kernel-strided`.
  - **Exactness:** every row must be exact (the replay's inputs make every sum exact).
- **Replay 2, ArmPL's plan flags** (`tools/armplflags08d.zsh`, no VASP): ArmPL planned
  once with `FFTW_ESTIMATE`, `FFTW_MEASURE` and `FFTW_PATIENT` on `b12`'s and `g331s`'s
  complex grids, 8 replicas, 64 buffers in turn. Not a gate, and nothing is built from
  it in this stage: it's worth a follow-up if MEASURE or PATIENT is at least 5% faster
  than ESTIMATE on an exchange grid with refill after execution.
- **Builds:** S is v0.8c's configuration (`v08c1`, `v08c1g`). T is S plus the fast path
  in the replay's mode (`v08d1`, `v08d1g`). A is unchanged. K is stock VASP, the port's
  own `vasp_gam` with no libvmb.
- **Steps and gates** (`tools/night08d.zsh`, one session, in this order; "no slower" =
  within 3% in every pair; every pair `CPU A/B consistent`, with gaps, edges and moments
  within the tolerances fixed above):

  | Step | Case | Order | Passes when |
  | --- | --- | --- | --- |
  | D1 | `b12` HSE06 fixed work (std) | S T T S S T | T at least 3% faster than S in every pair |
  | D2 | `g331g` HSE06 fixed work (gam) | S T T S S T | T no slower than S |
  | D4 | `b12` PBE, then `g331g` PBE | S T T S S T each | T no slower than S |
  | D3 | `c14` HSE06 fixed work (std) | S T T S S T | T no slower than S |
  | E | `g331g` HSE06 fixed work, then PBE (gam) | A K K A each | check, below |
  | L | `g331-lreal-pbe-sp` on `vasp_std` | A S S A | exploratory, below |

  - **#48 passes** when D1, D2, D4 and D3 pass. T then replaces S for v0.8e. If D1
    fails, the later T steps are skipped and S stays.
  - **Every T run on HSE06** must show calls served by the fast path, and every S and T
    run the selection's digest with 0 fallbacks.
  - **T and S aren't expected to be bit-identical** in kernel modes: the kernel sums in
    its own order.
- **Check E, stock `vasp_gam` against A.** v0.7's E3 found stock VASP within 0.5% of A
  on `vasp_std` PBE. Reported here for `vasp_gam`: K over A per pair on HSE06 and PBE.
  If stock differs from A by more than 1% in every pair of either case, the series'
  gam speedups are also reported against stock.
- **Check L, `LREAL = Auto`** (exploratory, not a gate; nothing changes in the series'
  inputs from it).
  - **What it is:** `g331-lreal-pbe-sp` is `g331-pbe-sp` with only `LREAL` changed
    (generator `tools/build_inputs08.py lreal`). VASP recommends real-space projection
    at this size, while the series fixes `LREAL = .FALSE.` at every size.
  - **Reported:** S over A per pair, beside the 1.02–1.05× of `LREAL = .FALSE.`
    (§2.1), and each build's time under both settings.
- **Conditions and stop rules.**
  - **Start:** the session starts only if every v0.8c gate passed (H1, H2, P1, B12,
    C14). Otherwise nothing runs.
  - **Deadline:** no run is launched that would end after 10:00 UTC on 20 Nov 2026,
    judged from its estimated length.
  - **Stop:** the chain ends at a selection fallback or a broken serving rule.
  - **T dropped:** if a T run on HSE06 shows no call served by the fast path, T is not
    used further and the chain goes on to E and L.
  - **No T:** if replay 1 gives no mode, the session runs E, L, and then V: one
    converged `v331` HSE06 pair, A then S (`v331-hse-conv`, timed launch to exit).
- **Expectation, not a gate:** `b12` HSE06 about 6–10% faster on T than on S, and
  `g331g` HSE06 about 2%.

**Amended 20 Nov 2026, stage v0.8e, before any of its runs: B is T, what a B run must
declare, a readiness step, the two blocks, and the projected cost on T.** Approved by the
user on 20 Nov 2026. The v0.8e amendment of 19 Nov stands except where this one replaces
it.

- **B is T** (§2.4): S plus the tiny-DGEMV fast path in mode `kernel` (commit `2f0136d`;
  std `v08d1`, gam `v08d1g`). A is unchanged (`v06a-off`, `v08g-off`). This replaces C's
  manifests and declaration in the 19 Nov amendment.
  - **What every B run must declare:** `accelerate true+kinds libarmpl_lp64.dylib
    n>=24,m>=32,k>=56 stride+small/accelerate`, the selection's digest (`670a6eea9354…`)
    with 0 fallbacks, and the fast path's mode `kernel`.
  - **The selected library** must serve requests on `g331g`, `v331` and `c14` with either
    functional and on `s221` HSE06, and none on `b12` and `g331s`.
  - **Every B HSE06 run** must show calls served by the fast path.
  - **On gam,** every B run must also show real-to-complex cache hits, as before.
  - **A B run that fails any of these** stops its system's step. The next system still
    runs.
- **Step 0, readiness, before any timed run:**
  - **The chain script** (`tools/series08.zsh`) gets B's manifests and the checks above.
    The runner's preflight (`--dry-run`) must pass for every launch of the chain.
  - **One profiled run of T:** `g331g` HSE06 fixed work, untimed, on a profiling relink
    of T. It gives a census to set beside v0.8c's on S (§2.3), to see where T's gain
    beyond the replay figure comes from (§2.4).
  - **It is not a gate.** If it gives a reason to change the configuration, the change is
    recorded here, with its gates, before the series starts.
- **The chain runs in two blocks, back to back,** started by a detached driver, as for
  v0.8d. No step needs a person.
  1. `S-b12 S-g331s S-g331g S-v331 S-c14`;
  2. `S-s221`.
  - **Block 2 starts only if** no B run of block 1 failed a declaration check.
  - **Within a system,** the order is as fixed: the PBE single point, then HSE06 fixed
    work, each A B B A A B in one session.
- **Projected cost on T,** replacing the 19 Nov table. Measured times are used where a
  system has run on that build. The rest are projections.

  | System | PBE, 6 runs | HSE06 fixed work, 6 runs | Basis |
  | --- | --- | --- | --- |
  | `b12` | 2 min | 5.9 h | A and T measured (§2.1, §2.4) |
  | `g331s` | 1.6 h | about 2.4 h | PBE measured on A and R. T on HSE06 is projected at about 1,000 s, from `v07r`'s 1,081 s |
  | `g331g` | 0.7 h | 1.1 h | A and T measured (§2.4) |
  | `v331` | 0.8 h | 1.1 h | A measured. T is projected from S (622.5 s) and `g331g`'s T over S |
  | `c14` | 3 min | 2.6–3.5 h | T measured. A hasn't run and is projected at 1.8–2.7× T |
  | `s221` | 0.6 h | 28–37 h | T is projected at about 3.1 h per run, from `Pc-s221`. A is projected at 2.0–2.8× T |

  That's about 17 h before `s221` starts, and 46–55 h in all.
  - **The range for A** comes from two measured ratios: `b12`'s A over T is 2.83, and
    `g331s`'s A over `v07r` was 1.77.
  - **`s221`'s HSE06 rotation** is one session of 28–37 h.
- **The budget rule:** the series stays inside the 125 h estimate. `s331` stays dropped
  for now, and its decision stays at the end of v0.8e, as fixed.
- **Timeouts are unchanged** (`tools/timeouts08.txt`). Each is still above twice its
  projected A run.
- **Unchanged from the 19 Nov amendment:** the inputs, the restarts and labels, both fold
  criteria, the agreement checks, the census items, the measures, the rule and rough costs
  for the converged headliners (#30), and the end of v0.8e.
- **Results** go to §2.5.

**Amended 22 Nov 2026, stage v0.8e, after both blocks and before the rerun: `b12` PBE is
run again.** Approved by the user on 20 Nov 2026, and started on their word on 22 Nov.
It's the one exception to "never retried", for a set the host disturbed (§2.5).

- **What runs:** `b12` PBE only, A B B A A B, n = 3, on the same inputs, manifests,
  declarations and timeout as the series. The labels are new (`Sr-b12-pbe-<i>-<A|B>`),
  so the disturbed set stays on disk and in the record.
- **It runs alone and detached** (`tools/rerun08e-b12.zsh`), on an idle host, with nothing
  else started until it ends.
- **The rerun replaces the disturbed set** in §2.5's `b12` PBE row only if both hold:
  - no process other than VASP is at 30% of a core or more in any of its 12 host
    snapshots;
  - B's mean is within 2% of T's quiet-host time, 18.53 ± 0.07 s (§2.4, D4).
- **The disturbed set stays listed beside it,** marked. If the rerun fails either
  condition, both sets are reported as measured, and neither is called the result.
- **The rerun is run once.** Whatever it shows is reported; it isn't repeated.
- **Amended again on 22 Nov 2026, after that rerun and before a second one.** Approved by
  the user the same day.
  - **The first rerun (`Sr-b12-pbe-*`) failed the host condition:** 9 of its 12 snapshots
    show iCloud sync (`fileproviderd`, `bird`, `cloudd`) at 80–156% of a core, with Mail
    and Spotlight. The cause was outside the host's own state: a minute before it, the
    agent pulled 6 commits (867 files, 104 MB of run outputs) into the repository on the
    iCloud-synced Desktop. B's condition passed (18.64 s).
  - **One more rerun,** `Sr2-b12-pbe-<i>-<A|B>`, under the same two conditions. It's the
    last. If it fails either one, all three sets are reported as measured, and none is
    called the result.
  - **Before it starts,** the host is checked quiet, and nothing writes to the iCloud-synced
    folders until it ends.
  - **The first rerun is reported as measured** beside the others whatever the second
    shows.

**Amended 22 Nov 2026, stage v0.8f, before any of its runs: its plan, its code, build G,
step 0 and the chain.** Agreed with the user on 21 Nov 2026 (Parts 1 and 2) and 22 Nov 2026
(Parts 3 and 4). Tracking: #61; PR #64. None of its four parts can change T, and nothing in
v0.8e changes.

- **Code** (commit `666f1ed`): a build option gives `auto` mode a GPU region, m·n ≥
  `AUTO_MIN_MN` and m·n·k ≥ `AUTO_MIN_MNK`. It's empty by default, so `auto` still serves
  every call on the CPU and T's defaults don't change.
  - **The rank report declares it** (`auto_region`, null when empty), and
    `scripts/vmb_evidence.py` checks it: well formed, the same on every rank, and an `auto`
    run without a region sends no call towards the GPU.
  - **Tests:** calls inside and outside v0.4's region in both orientations, the region off,
    an invalid override, and the empty default; the declaration and the evidence on rank
    reports. `make test` passes.
- **Build G** (`relink-v08f1-std`): T's build defaults plus v0.4's region (m·n ≥ 16,384
  and m·n·k ≥ 1.5e7), `vasp_std` only. One executable, four manifests: `v08f1-off` (O),
  `v08f1-force` (F), `v08f1-auto` (R) and `v08f1-check` (forced, with the shadow check).
  They pin the aggregator copy `tools/vmb_evidence-v08i.py`.
- **Step 0, from T's PBE runs in v0.8e** (rank 0–7 shape telemetry of `Se-<sys>-pbe-2-B`):
  - **`s221`:** 0 of 828,639 ZGEMM calls are inside the region. So `s221` has no R runs.
  - **`g331s`:** 53,560 of 469,368 calls are inside it (6,695 per rank), with 293 s of the
    8 ranks' 822 s of ZGEMM time: about 3.8% of a rank's 954 s. That's the most R could
    save if the GPU took no time at all.
- **One detached chain** (`tools/chain08f.zsh`, log `series-F.log`), CPU-only parts first,
  the GPU last, so no GPU run comes before a CPU timing. Every launch passed the runner's
  preflight on 22 Nov 2026 (61 launches).
  1. **Part 3's probes:** `Pm-<sys>`, one B r2SCAN run per system, untimed.
  2. **Part 2:** the layout at NCORE 4.
  3. **Part 3:** r2SCAN.
  4. **Part 4:** the attribution ladder.
  5. **Part 1:** the GPU.
- **Unchanged rules:** one launch at a time through the runner, the memory gate, no
  retries, `LOOP+` as the measure with elapsed time beside it, host snapshots before and
  after every run, runs copied to Scratch. A run that isn't complete, or doesn't declare what
  it should, stops its own step; the next step still runs.

*Part 1, the GPU* (build G, `vasp_std` PBE single point, NCORE 1).

| Step | Case | Order | Runs | Timeout per run |
| --- | --- | --- | --- | --- |
| C1 | `s221`, forced with the shadow check, untimed | one run | 1 | 5,400 s |
| U1 | `s221` | O F F O O F | 6 | O 900 s, F 2,400 s |
| C2 | `g331s`, forced with the shadow check, untimed | one run | 1 | 10,800 s |
| U2 | `g331s` | O F R R F O O F R | 9 | O 7,200 s, F and R 5,400 s |

- **Every run declares T's configuration** (as v0.8e's B runs), and the region.
- **Its evidence must show:** O submits nothing to the GPU; F and R submit as many calls as
  they consume; R submits exactly the census's 53,560 calls; C1 and C2 pass the shadow
  check with no failure and a worst err/tol of at most 1. A run that fails this stops its
  system's step.
- **Stop rule:** a shadow failure, or a C run that doesn't complete, cancels that system's
  timed runs.
- **Passes when** F or R is at least 3% faster than O in every block (U1's three O/F
  pairs; U2's three O, F, R triples). If nothing passes, "no gain from the GPU" extends to
  48 and 108 atoms. If R passes on `g331s`, it is a finding: the region stays unshipped in
  v0.8.0, and the GPU track (#13, #17) takes it up.
- **Agreement:** every O/F and O/R pair `VASP-verified` by `scripts/compare_runs.py`, with
  gaps and band edges within 1 meV.

*Part 2, the layout* (8 ranks, NCORE 4, KPAR 1; A against T).

| Step | Case | Order | Runs | Timeout per run |
| --- | --- | --- | --- | --- |
| L1 | `b12` PBE | A B B A A B | 6 | 600 s |
| L2 | `b12` HSE06 fixed work | A B | 2 | 14,400 s |
| L3 | `g331g` HSE06 fixed work | A B | 2 | 14,400 s |

- **NCORE changes the band groups and the FFT layout,** and so what the routes and the FFT
  selection see. Here the serving counts are recorded from the rank reports, not required.
- **Not a gate.** Reported: T over A at NCORE 4 beside NCORE 1's figure, and each build's
  NCORE 4 time over its NCORE 1 time.
- **Wording rule:** if T over A at NCORE 4 is within 10% of NCORE 1's, the manuscript says
  the gain held at both settings on the cases tested. Otherwise it gives both figures and
  names the layout as a limitation.
- **Every pair** `CPU A/B consistent`, with gaps and moments within §1's tolerances.

*Part 3, r2SCAN* (NCORE 1; A against T). The cases are each system's PBE single point
with `METAGGA = R2SCAN` in place of `GGA = PE`; `LASPH = .TRUE.` is already on, and the
POTCARs (Ti_pv, O, Co) carry the kinetic-energy density.

| Step | Case | Order | Runs | Timeout per run |
| --- | --- | --- | --- | --- |
| — | `Pm-<sys>`: one B run per system, untimed | — | 4 | as below |
| M1 | `b12` | A B B A A B | 6 | 600 s |
| M2 | `c14` | A B B A A B | 6 | 600 s |
| M3 | `g331g` (`vasp_gam`) | A B B A A B | 6 | 3,600 s |
| M4 | `s221` | A B B A A B | 6 | 3,600 s |

- **The probes set the serving rule:** a system's B runs must serve requests from the
  selected library if its probe did, and none if it didn't.
- **Budget rule:** M4 is dropped if the probes put the stage above 12 h. The stage is
  counted as the other parts at their centre estimates (9.65 h: Part 1 4.7, Part 2 2.5,
  Part 4 2.45), plus the probes' time, plus each six projected as 3 × the probe's `LOOP+` ×
  (1 + the system's PBE A over T in v0.8e).
- **Every pair** `CPU A/B consistent`, with gaps and moments within §1's tolerances.
  Reported: T over A per system, beside its PBE and HSE06 figures.

*Part 4, the attribution ladder* (`c14` HSE06 fixed work, NCORE 1, restarted from `W-c14`).
One run per rung, in one session, each declaring its own configuration.

| Rung | Manifest | Adds |
| --- | --- | --- |
| 1 | `v06a-off` | A, the v0.5 OpenBLAS start |
| 2 | `v06a-accel-cache` | v0.6: Accelerate BLAS and the FFTW plan cache |
| 3 | `v07r` | v0.7: the ArmPL FFT and the ZGEMM shape route |
| 4 | `v08s3` | v0.8a: the DGEMV stride route |
| 5 | `v08c1` | v0.8c: the FFT library chosen per kind and grid |
| 6 | `v08d1` | v0.8d: the tiny-DGEMV fast path (T) |

- **v0.8b's change** acts on `vasp_gam` only, so it has no rung here.
- **Not a gate.** Reported: each rung's `LOOP+` and its step over the rung before. With
  one run per rung, a step under 1% isn't resolved (v0.8e's repeats spread 0.3–0.9%).
- **A check on the session:** rungs 1 and 6 against v0.8e's `c14` HSE06 means (2,390.7
  and 1,132.6 s).
- **Agreement:** every rung against rung 1, `compare_runs.py --fixed-work`,
  `CPU A/B consistent`.

*Cost:* 10.3–14.8 h, about 12 h at the centre (#61). Results go to §2.6.

**Added 22 Nov 2026, during the v0.8f chain and before these runs: profiles of r2SCAN
against PBE, after the chain.** Asked for by the user. Untimed, not a gate.

- **Why:** r2SCAN's speedup falls between PBE's and HSE06's (b12 1.73×, `c14` 1.40×). Its
  rank reports show about 5× PBE's FFT plan requests per SCF step, with the same ZGEMM
  count. The profiles test that the gain follows the FFT share.
- **What runs** (`tools/handover08f.zsh`, detached; it starts when the chain exits):
  1. **`g331g` PBE and r2SCAN** single points on T's `vasp_gam` profiling relink
     (`v08d1gp`), labels `N-g331g-pbe-T` and `N-g331g-r2scan-T`. With v0.8e's profiled
     HSE06 run on the same cell and build (`N-g331g-hse-T`), all three functionals.
  2. **Only if it is before 08:30 UTC on 23 Nov 2026,** so that the profiles end before
     about 09:00: a `vasp_std` profiling build of T's configuration (`tools/prep08fp.zsh`,
     `relink-v08f1p-std`, manifest `v08f1sp`), then b12 and `c14` PBE and r2SCAN single
     points on it, labels `N-<sys>-<pbe|r2scan>-Tf`.
- **The `vasp_std` build** is made from the current library sources (`666f1ed`): T's
  plus the GPU region, which is empty by default, so it behaves as T. Its source digest
  differs from T's, and its runs are labelled `Tf` for that.
- **Reported:** each run's time split by library call (FFT, ZGEMM, DGEMV, DGEMM) from
  rank 0's profile, beside its functional's T over A in the series and v0.8f.

**Amended 23 Nov 2026, stage v0.8g, before any of its runs: its plan, the costs
re-projected, and the chain.** Agreed with the user on 23 Nov 2026: the headliners `b12`
at 8×8×4 and `v331` (the v0.8g note at the top), and `s331`'s pair on PBE and HSE06.
Tracking: #65; PR #67.

- **One detached chain** (`tools/chain08g.zsh`, log `series-G.log`), in this order, so
  that the headline doesn't wait on `s331`:
  1. **`C-v331`:** six HSE06 runs of `v331` to convergence, A B B A A B, `vasp_gam`,
     restarted from `W-v331`. Labels `Cv-v331-<i>-<A|B>`.
  2. **`C-b12k884`:** six HSE06 runs of `b12` at 8×8×4 to convergence, A B B A A B,
     `vasp_std`, restarted from `W-b12k884`. The inputs are v0.6's T1/T2 case, copied
     unchanged (`b12-k884-hse-conv`). They keep T1's `LWAVE`, `LCHARG` and
     `LVHAR = .TRUE.`, unlike the series' cases, so that A's runs repeat T1.
  3. **`S-s331`:** `s331`'s pair, moved from v0.8e. The PBE single point, A then B, then
     HSE06 fixed work, A then B, restarted from `W-s331`. Labels
     `Se-s331-<pbe|hse>-<1-A|2-B>`, the first two positions of the series' order.
  4. **`N-s331`:** untimed. One T run of `s331`'s PBE single point with macOS `sample`
     windows on 2 of the 8 ranks (three of 60 s, about 10, 21 and 32 min in), for §1's
     census item: ScaLAPACK's share at 504 bands. It runs after the timed runs so that
     none of them is disturbed. An `LSCALAPACK = .FALSE.` pair is considered only if the
     share is above 1%, as fixed, and isn't part of this chain.
     **Changed 23 Nov 2026, by the user, before the chain started:** `N-s331` runs
     first, on its own (log `series-G-N.log`), and the chain then runs steps 1–3. It is
     untimed and no other run is going, so no timed run is disturbed either way.
- **The converged runs** follow #30's setup:
  - **The measure** is whole-job wall time, launch to exit (the runner's `elapsed_s`),
    with `LOOP+` beside it. The PBE precursor is reported separately.
  - **A and B restart from the same WAVECAR.** EDIFF 1e-6, NELM 100.
  - **A run must end by reaching EDIFF.** One that runs out of steps stops its system.
  - **Step counts:** A and B are expected to take the same number of SCF steps. If they
    don't, all six runs are reported as measured, with the time per SCF step beside the
    time to solution, and nothing is rerun.
- **Every run** must complete and declare its configuration, as v0.8e's runs do. On T:
  the selected library serves requests on `v331`, and none on `b12` and `s331` (the
  selection lists none of their grids); every T HSE06 run shows calls served by the fast
  path. A run that fails stops its own step, and the next step runs. No retries.
- **Agreement:** every A/B pair (runs 1/2, 4/3, 5/6, and `s331`'s two pairs) is
  `CPU A/B consistent` by `compare_runs.py` (`--fixed-work` for `s331`'s HSE06 runs),
  and the observables agree within 1 meV and 0.001 μB: the gaps and band edges, and for
  `v331` the total moment and the Ti site moments.
- **The session check:** `b12`'s A runs against T1's 52,056 s (`LOOP+`, v0.6).
- **Costs,** re-projected from v0.8e's runs, each split into its SCF steps and its forces:

  | Step | A per run | T per run | Runs | Machine time |
  | --- | --- | --- | --- | --- |
  | `C-v331` | 3,900–9,900 s | 3,200–8,100 s | 6 | 5.9–15.0 h |
  | `C-b12k884` | 52,056 s (T1, measured) | about 20,500 s | 6 | about 60 h |
  | `S-s331` | PBE about 1.2 h; HSE06 34–44 h | PBE about 1.1 h; HSE06 16–21 h | 4 | 52–68 h |
  | `N-s331` | — | about 1.1 h | 1 | about 1.1 h |
  | **Total** | | | 17 | **about 120–145 h (5–6 days)** |

  - **`v331`:** 15–40 SCF steps, at v0.8e's 241 s (A) and 198 s (T) per step, plus 248 s
    and 202 s for the forces. About 1.22× at 20 steps.
  - **`b12` at 8×8×4:** v0.8e's T over A on the 6×6×4 cell (2.45× per SCF step, 3.44× on
    the forces), applied to T1's 12 steps of 3,806 s and its 6,388 s of forces. About
    2.5×.
  - **`s331`:** §2.2's projection from the stopped probe (6–8 h per SCF step and 7–9 h of
    forces on R), scaled by `s221`'s measured T over R (0.83 per step, 0.85 on the
    forces), and A by `s221`'s A over T (1.82 per step, 2.68 on the forces).
- **Timeouts** only stop a hung run, at about twice the projected A run: `v331`
  21,600 s, `b12` 108,000 s (twice T1), `s331` 10,800 s (PBE) and 324,000 s (HSE06).
- **The runner's preflight** passed for all 17 launches on 23 Nov 2026
  (`DRY=1 tools/chain08g.zsh`), with manifests, inputs and restart donors checked. The
  sampler was tested on stand-in processes.
- **Host:** the series' rules. The Mac stays on AC with the lid open, and nothing writes
  to the repository or the workspace while the chain runs, so the write-up waits for it.
- **After the runs:** the extracts and output files; §2.7 (v0.8g) and the v0.8 summary
  (speedup against size, functional and code path, with spread, and the agreement
  tables); the README, CHANGELOG and #10; then the v0.8.0 release.

**Added 23 Nov 2026, by the user, during `Cv-v331-2-B`: energy to solution.** A
measure beside the time, not a gate.
- **The logger** (`tools/power08g.zsh`, detached, no root) appends one reading every
  10 s to `power-G.tsv` from 18:53:16 UTC: the Mac's battery controller (`ioreg`,
  `AppleSmartBattery`), with the adapter's power and its accumulators, the battery's
  power, the supply voltage, and how many VASP ranks are running. It doesn't touch VASP.
- **Energy to solution** is the whole Mac's mean power over the run times the whole-job
  time. The mean power is the adapter's, from its accumulators, minus the battery's (the
  battery supplies the Mac when the charger gives less than it draws). Runs that started
  before the logger (`Cv-v331-1-A` and `-2-B`) have none.
- **Energy above idle** subtracts an idle baseline, measured after the runs (below).

**Added 24 Nov 2026, by the user, before `Cv-b12k884-5-A`: CPU-cluster power on two
pairs.** `pm08g.zsh`, started by the user as root on 25 Nov at 09:54 UTC, runs
`powermetrics` (samplers `cpu_power`, `gpu_power` and `thermal`, every 10 s) over
`Cv-b12k884-5-A` and `-6-B` (`pm-G.txt`), then over the after-chain `v331` pair and the
idle baseline (`pm-G-P.txt`). It shows where B's extra power goes. Its cost to the runs
wasn't measured beforehand; §2.7 reports what the runs show. A second copy, started at
the same time by mistake, was stopped by the user before it sampled.

**Added 24 and 25 Nov 2026, by the user, before any of their runs: the after-chain
runs.** `pair08g.zsh` (detached, log `series-G-P.log`) waits for the chain to end, then
runs, never retried:
- **`Se-s331-pbe-3-B`, `-4-A`, `-5-A` and `-6-B`** (25 Nov): positions 3–6 of A B B A A
  B, so that `s331`'s PBE single point has n = 3 per condition. They're launched as the
  chain launches positions 1 and 2, with the same case, manifests, timeout and checks,
  and only if both of those passed. The first version of the script (24 Nov), without
  them, was stopped before it ran anything (`pair08g.v1.zsh`).
- **`Pw-v331-1-A` and `-2-B`** (24 Nov): `v331`'s converged run, A then B, as
  `C-v331`'s, with `powermetrics`. A profiling pair, reported beside `C-v331`, not one of
  its n = 3.
- **The idle baseline:** 2,400 s with no VASP running. The baseline is the mean power of
  its last 1,800 s.
- **Power readings:** it appends them to `power-G.tsv` itself, as the chain's logger
  stops with the chain.

## 2. Results

### 2.1 v0.8a (17–18 Nov 2026)

#### First night: the frozen v0.7 configuration (`v07r`) against the v0.5 start

A B B A A B, n = 3 each, one session (17 Nov 18:33 – 18 Nov 09:08 UTC). Every pair is
`CPU A/B consistent`, and the observables agree (`compare_observables.py`: gaps and
moments within 1 meV and 0.001 μB). Times are `LOOP+`, in seconds; the speedup is mean A
over mean B, with the per-pair range in brackets.

| System | PBE: A | PBE: B | PBE speedup | HSE06: A | HSE06: B | HSE06 speedup |
| --- | --- | --- | --- | --- | --- | --- |
| `b12` (12 atoms, std, 6×6×4) | 25.7–26.0 | 18.5–18.7 | **1.39×** (1.38–1.40) | 5,245–5,271 | 1,949–1,953 | **2.70×** (2.69–2.70) |
| `g331s` (108 atoms, Γ, std) | 970–974 | 1,277–1,297 | **0.76×** (0.75–0.76) | 1,911–1,919 | 1,080–1,084 | **1.77×** (1.77–1.78) |
| `g331g` (108 atoms, Γ, gam) | 431–432 | 422–442 | **0.99×** (0.97–1.02) | 742–744 | 799–804 | **0.93×** (0.92–0.93) |
| `v331` (O vacancy, Γ, gam) | 474–475 | 461–469 | **1.02×** (1.01–1.03) | 729–732 | 787–790 | **0.93×** (0.93) |

- **The 12-atom headline is reproduced in one session:** v0.7's 2.7× on TiO2 HSE06
  fixed work, now an in-session triplicate with under 0.5% spread.
- **The vacancy** (`NUPDOWN = 2`, PBE+U relaxed geometry) ends with the moment spread
  over the three Ti next to the vacancy (0.26, 0.25 and 0.20 μB), not two localised
  Ti³⁺. A and B agree on it.
  - **Corrected 21 Nov 2026:** those three values are the PBE+U precursor's (`W-v331`:
    0.256, 0.253 and 0.202 μB). The timed PBE runs give 0.233, 0.231 and 0.161 μB on the
    same three Ti, here and in v0.8e, and v0.8e's HSE06 runs give 0.244, 0.241 and
    0.184 μB (§2.5). The description stands.
- **Disturbance:** a background Spotlight/ML job (`spotlightknowledged`) ran during
  `g331g` PBE runs 2–5. The A runs didn't move, but B's did (422–442 s). That would fit
  the job using the matrix units, though it's an inference. The pairs stay inside the
  gates' noise and are reported as measured.

#### The two large-cell regressions

- **#37, Davidson ZGEMM (no change):** at the default block (NSIM 4, 8 band groups,
  n = 8), the replay of the large-cell Davidson families (`tools/plans08.py`, 36
  shapes) found no candidate. With 8 processes, OpenBLAS was 2–2.5× faster than
  Accelerate. The ZGEMM rule stays.
- **#39, projector DGEMV (std, large cells):**
  - **Where:** all of `g331s` PBE's loss is in EDDAV (VASP's timers), with ZGEMM and
    FFT ruled out. On A, unit-stride DGEMV (`PROJ1`/`VNLAC0`) is about 65% of a rank's
    time. On B, every rank lost 16–22% to MPI waits.
  - **Per call:** in the projector replay with 8 processes, Accelerate is faster on
    average, but its per-call times spread widely across processes, and its slowest
    replica lost.
  - **The boundary:** the boundary replay showed it's the **stride**. VASP's HSE06
    augmentation DGEMVs have `incx = incy = 2`, where OpenBLAS is 10–14× slower than
    with stride 1. That is where v0.5's HSE06 gain came from.
- **#40, gam FFT plans:** on `vasp_gam` the plan cache never fires (0 hits, against
  285,592 on `g331s` HSE06). B re-plans every real-to-complex FFT through ArmPL's
  planner. That's for stage v0.8b.

#### The DGEMV route: B′ and B‴

Same session as each other within a gate, every pair `CPU A/B consistent`.

| Gate | Case | Result | Verdict |
| --- | --- | --- | --- |
| G1 | `g331s` PBE: A, `v07r`, B′ (stride) | B′ 949–953 s; A 971–972 s; `v07r` 1,276–1,286 s. B′ is 1.02–1.05× faster than A and 1.34–1.41× faster than `v07r` in every block | pass |
| G2 | `b12` PBE: `v07r` against B′ | B′ 3.3–4.1% slower | **fail** |
| G2b | `b12` PBE: `v07r` against B‴ (stride + small) | B‴ / `v07r` = 1.011, 0.999, 0.993 | pass |
| G1s | `g331s` PBE: B′ against B‴ | 951.4 s against 951.0 s; no small calls (3,320,352 large unit-stride calls per rank) | pass |
| G3 | `b12` HSE06: `v07r` against B‴ | B‴ / `v07r` = 1.0015, 0.999, 0.999 (`v07r` 1,947–1,955 s, B‴ 1,949–1,953 s) | pass |

At 12 atoms, B‴ sends every DGEMV where `v07r` does: on HSE06, 330,946,560 strided and
66,288 small unit-stride calls per rank, and no large ones. On the 108-atom
projectors it sends them to OpenBLAS, as B′ does.

**The v0.8a configuration: B‴**, i.e. `v07r` with the DGEMV route `stride+small`
(`v08s3`, `v08s3g`; commit `7f124e8`). It passes every v0.8a gate. DGEMM stays on
Accelerate until G4 decides it in v0.8b.

| Case | B‴ over A (v0.5 start) | B‴ over `v07r` |
| --- | --- | --- |
| `b12` PBE (12 atoms) | ≈1.39× | ≈1.00× (G2b) |
| `b12` HSE06 (12 atoms) | ≈2.70× | ≈1.00× (G3) |
| `g331s` PBE (108 atoms, std) | ≈1.02× (G1 via B′, G1s) | ≈1.35× (G1 via B′, G1s) |

- **B‴ against A at 12 atoms** comes from comparing across gates: B‴ matches `v07r`
  within each gate, and `v07r` against A is the first night's triplicate.
- **Not yet measured on B‴:** `g331s` HSE06 and the gam cases. Those are re-measured on
  the final configuration in v0.8c, after v0.8b's gam fix.
- **Gate runs** are in `~/vasp-runs/v0.8` (`G1-…`, `G2-…`, `G2b-…`, `G1s-…`, `G3-…`) and
  copied to Scratch.

### 2.2 v0.8b (18–19 Nov 2026)

**Result.** These runs used one M3 Max at eight ranks, with three blocks per case.
- **On the two Γ-point TiO2 HSE06 workloads** (`g331g`, and `v331` with its O vacancy;
  2 SCF steps plus forces, VASP's `LOOP+`), C (B‴ plus the r2c/c2r plan cache) ran:
  - 1.085–1.091× as fast as R, v0.8a's configuration B‴;
  - 1.003–1.014× as fast as A, the v0.5 OpenBLAS/FFTW start.
- **The cache recovered v0.8a's gam regression:** on these workloads, R ran 0.92–0.93×
  as fast as A. #40's estimate of perhaps 1.3–1.5× over A did not materialise.
- **On `vasp_std`, only the two `b12` controls were measured:** C matches R on both.
- **G4 keeps DGEMM on Accelerate.** Its PBE blocks alone rule the switch out under the
  predeclared rule. Its HSE06 blocks were mixed and overlapped Spotlight activity.

**The chain.** One chain (`tools/night08b.zsh`) ran from 18 Nov 18:58 to 19 Nov 09:17 UTC:
45 gate runs, then 6 probe runs, of which 5 completed (`P-s331` was stopped, below).
- **Times** are `LOOP+`, in seconds. "X over Y" is Y's time over X's within a block (one
  run of each build), so above 1 means X is faster.
- **Per-run data:** [`docs/data/v0.8b-runs.tsv`](data/v0.8b-runs.tsv) gives case,
  manifest, block, position, `LOOP+`, elapsed time, host load and flags, and the
  `compare_runs.py` result. [`docs/data/v0.8b-observables.tsv`](data/v0.8b-observables.tsv)
  gives the observables comparisons.

**Numerical checks.** Each gate run was compared with its rotation's first C run, and
that run with the rotation's first run: 45 comparisons.
- **`compare_runs.py`** (`--fixed-work` for HSE06): all 45 are `CPU A/B consistent`.
  - **What it checks:** for these single points it thresholds |ΔTOTEN|/N at 1e-5 eV/atom
    and reports the force and stress differences. It thresholds those only for
    relaxations.
  - **Largest differences:** |ΔTOTEN|/N 8.3e-10 eV/atom (F3); force 1e-6 eV/Å (F1, G4h);
    stress at most 1e-5 kB where VASP wrote it (the PBE runs).
- **`compare_observables.py pair`**, on the same 45 comparisons:
  - **What it compares:** band edges and gaps, per spin and overall. For the
    spin-polarised `g331g` and `v331`, also the total moment and every site moment (108
    and 107 sites).
  - **Result:** every difference is 0 at the printed resolution (1e-4 eV for
    eigenvalues, 1e-3 μB for moments).
  - **Build pairs covered:**
    - on `g331g`: A–C and C–D on PBE (G4p); A–C and R–C on HSE06 (F1); C–D on HSE06 (G4h);
    - on `v331`: A–C and R–C on HSE06 (F2);
    - on `b12`: R–C (F3, F3p);
    - plus C–C repeats in each.
- **Test coverage of the cache** (§1's amendment says "on FFTW and on ArmPL, on the
  108-atom grids"; precisely):
  - cached r2c/c2r plans are bit-identical to fresh plans in place, with new arrays and
    through `dfftw_execute_`;
  - on FFTW, only at 6×5×8 (`tests/test_blas_fftw.c`);
  - on ArmPL, at 90×90×80 and 70×70×60 (`tests/test_fftw_shim.c`, `make test-armpl`);
  - the production grids are not tested on FFTW.

#### Gates: the gam plan cache (#40) and G4

| Gate | Case | Mean ± SD (s), n = 3 | Per block | Verdict |
| --- | --- | --- | --- | --- |
| F1 | `g331g` HSE06 fixed work (gam) | A 742.8 ± 1.0; R 799.6 ± 0.7; C 734.9 ± 1.8 | C over A 1.0118, 1.0067, 1.0141; C over R 1.0900, 1.0849, 1.0894 | pass |
| F2 | `v331` HSE06 fixed work (gam) | A 729.0 ± 1.2; R 790.7 ± 0.5; C 725.7 ± 0.8 | C over A 1.0071, 1.0028, 1.0037; C over R 1.0913, 1.0878, 1.0898 | pass |
| F3 | `b12` HSE06 fixed work (std) | R 1,948.6 ± 1.8; C 1,950.0 ± 1.6 | C over R 0.9993, 0.9993, 0.9992 | pass |
| F3p | `b12` PBE (std) | R 18.62 ± 0.11; C 18.62 ± 0.07 | C over R 1.0027, 0.9983, 0.9991 | pass |
| G4p | `g331g` PBE (gam) | A 431.0 ± 1.3; C 429.3 ± 0.4; D 441.2 ± 0.1 | C over D 1.0276, 1.0269, 1.0289; C over A 1.0006, 1.0044, 1.0072 | DGEMM stays |
| G4h | `g331g` HSE06 fixed work (gam) | C 740.8 ± 3.2; D 744.3 ± 2.3 | C over D 0.9990, 1.0116, 1.0037 | DGEMM stays |

- **#40 passes** (F1 to F3p), so C replaces B‴.
  - **The cache serves the r2c/c2r plans.** Rank 0 of `g331g` HSE06 has 285,592 hits
    (141,446 r2c, 144,146 c2r) against 4 misses. `v331` HSE06 has 282,338 and `g331g`
    PBE 18,578.
  - **`vasp_std`:** only the two `b12` controls were measured, and C matches R on both.
    They make no r2c/c2r plans.
- **G4: DGEMM stays on Accelerate.**
  - **The rule:** DGEMM moves to OpenBLAS only if D is at least 3% faster than C in
    every pair of both halves.
  - **G4p:** D is 2.7–2.9% slower in every block, which alone rules the switch out.
  - **G4h:** mixed (D 0.1% faster, then 1.2% and 0.4% slower). It ran during the
    Spotlight activity below.
- **Host:** a Spotlight/ML burst (`corespotlightd`, `spotlightknowledged`) ran
  03:09–04:25 UTC, over F3p and all of G4h.
  - **G4h's SDs** are 0.43% (C) and 0.31% (D). Every other build's is at most 0.29%,
    except F3p's 18.6 s runs (0.4–0.6%, about 0.1 s).
  - **The other flags** are Spotlight's indexer (`mds_stores`) at run boundaries. Each
    run's flags are in the runs extract.
- **The 12-atom std figures are carried forward across gates,** not measured against A
  within one session on C:
  - C matches R on `b12` (F3, F3p);
  - R matches `v07r` (v0.8a's G2b and G3);
  - `v07r` against A is v0.8a's first night: 2.70× on HSE06, 1.39× on PBE.

#### FFT replays: buffer reuse in `vasp_gam`'s transforms

- **With one process,** ArmPL runs `vasp_gam`'s r2c and c2r transforms 1.3–1.9× as fast
  as FFTW (replays below).
- **In VASP,** C (ArmPL, cached plans) is 1.01× as fast as A (FFTW, planned per call)
  over the whole `LOOP+`. That ratio also covers the non-FFT work, and A and C differ in
  BLAS routing too.
- **FFTW's share:** FFTW took about half of an A rank's samples on gam HSE06 (#40's
  10 s sample).

Three replays, with no VASP, examine how buffer reuse affects the FFT part. Each fixed
its criterion in its script before its run. The invocations, weights, criteria and every
median are in [`docs/data/v0.8b-fft-replays.tsv`](data/v0.8b-fft-replays.tsv).

The table gives per-rank times. It weights each median by `g331g` HSE06's transform
counts (141,446 r2c and 144,146 c2r: rank 0 of F1's third run), at the exchange shapes
(70×70×60), with 8 processes at once:

| Replay treatment | FFTW, planned per call (A's mode) | ArmPL, cached (C's mode) | Ratio |
| --- | --- | --- | --- |
| One buffer per process, refilled before execution (`fftmem08b`) | 318 s | 215 s | 1.48× |
| 64 buffers in turn, refilled before execution (`fftrot08b`) | 329 s | 297 s | 1.11× |
| 64 buffers in turn, refilled after execution (`fftrot08b`) | 330 s | 305 s | 1.08× |

- **What the replays show:** at 8 processes, the transforms are sensitive to buffer
  reuse.
  - Rotating through 64 exchange-grid buffers lowers the ratio from 1.48× to 1.11×.
    Refilling after execution instead of before lowers it to 1.08×.
  - With rotation, ArmPL's exchange-shape transforms slow by 1.2× (forward) and 1.5–1.6×
    (inverse), and FFTW's by 2–5%.
  - With one process, rotation costs both libraries 3–20%.
- **What they don't show:** VASP's buffer addresses, cache residency and DRAM bandwidth
  were not measured, and the replays cover the FFT part only. Buffer-reuse sensitivity
  is a plausible contributor to C's small gain over A, not an established cause.
- **A fixed buffer per plan** (`fftfix08b`; its criterion was at least 7% off ArmPL's
  cached FFT time):
  - in this replay, copying each buffer into the plan's own array and back raises the
    per-rank time 1.7% (refill before execution) and 1.8% (refill after) at the
    exchange shapes, and 5–11% at the orbital shapes;
  - not worth building on this evidence.
- **`fftmem08b`'s own criterion came out mixed.** It required FFTW over ArmPL cached at
  least 1.3 with 1 process and at most 1.1 with 8, in every shape. With one buffer and 8
  processes, ArmPL kept most of its advantage on the forward transforms and lost much of
  it on the inverse ones.

#### v0.8c's probes (on R)

Six probe runs; five completed.

| System | `W-` (PBE precursor) | `P-` (HSE06): 1 SCF step | forces (`FORHF`) | `P-` `LOOP+` |
| --- | --- | --- | --- | --- |
| `s221` (48 atoms, 3×3×4) | 303.6 s, 17 steps | 4,362 s | 4,889 s | 9,260 s (2.6 h) |
| `s331` (108 atoms, 2×2×4) | 3,923 s, 18 steps | not reached | — | stopped at 51 min |
| `c14` (Co3O4, 14 atoms, 4×4×4) | 25.4 s, 19 steps | 345 s | 469 s | 815 s |

- **`P-s331` was stopped** at 09:03 UTC, 51 min in, before its first SCF step finished.
  That was the user's decision, and a deviation from the plan's probe list.
  - **Why:** projected from `s221`, its step would take 6–8 h and its forces 7–9 h, past
    its 12 h timeout. The projection scales k-point pairs × bands² × grid, plus the 1.5×
    extra seen from 12 to 48 atoms.
  - **Its metadata reads `reason: completed`,** with `launcher_status: 1` and evidence
    `INCOMPLETE`. The chain logged it as not completed.
- **Co3O4:** the antiferromagnetic start holds in the PBE precursor and after the probe's
  one HSE06 step. The tetrahedral Co are at ±2.28 and ±2.56 μB, the octahedral Co at 0,
  and the total moment is 0. A converged HSE06 run hasn't checked it yet.
- **Projected HSE06 fixed-work cost** (2 SCF steps plus forces; all of these are
  projections):
  - **Per R run:** `s221` about 3.8 h and `c14` about 19 min, from their probes. `s331`
    about 19–25 h, from `s221`'s probe, since its own was stopped.
  - **Six runs:** A takes 1.8–2.7× R's time (std HSE06 A/B was 2.70× at 12 atoms and
    1.77× for 108 atoms at Γ, §2.1). That gives `s221` 32–42 h, `s331` 160–280 h and
    `c14` 3–4 h.
  - **v0.8c applies its budget rule** to these before its runs.

#### Fold check: failed as fixed

The agreement table requires the PBE energy per atom across steps 1–3 to agree within
1e-5 eV/atom (`compare_observables.py fold`). Against `b12` PBE (F3p's first run), the R
precursors fail it:

| Cell | ΔTOTEN/N (eV/atom) | ΔTEWEN/N (eV/atom) | Residual: all other terms (eV/atom) |
| --- | --- | --- | --- |
| `s221` (48 atoms) | −4.823e-5 | −4.841e-5 | +1.77e-7 |
| `s331` (108 atoms) | −9.575e-5 | −9.594e-5 | +1.83e-7 |

- **Failed:** |ΔTOTEN/N| is 4.82e-5 and 9.58e-5 eV/atom, against 1e-5. Almost all of it
  is VASP's Ewald term (TEWEN). The sum of the other terms differs by about 2e-7 eV/atom.
- **The inputs fold exactly:**
  - the INCARs differ only in `LWAVE`, `SYSTEM`, `NBANDS` and the FFT grids, which
    scale 4× and 9× with the cells;
  - the k-meshes are 6×6×4, 3×3×4 and 2×2×4.
- **This result stands.** Any revised criterion is recorded prospectively in #44, before
  v0.8c's runs.

#### The v0.8b configuration: C

C is B‴ plus the r2c/c2r plan cache (commit `46ee3ba`; manifests `v08b1`, `v08b1g`), with
DGEMM on Accelerate. It passes every v0.8b gate and replaces B‴ for v0.8c.

| Case | C over A (v0.5 start), per block | C over B‴, per block |
| --- | --- | --- |
| `g331g` HSE06 (108 atoms, Γ, gam) | 1.007–1.014 (F1) | 1.085–1.090 (F1) |
| `v331` HSE06 (O vacancy, Γ, gam) | 1.003–1.007 (F2) | 1.088–1.091 (F2) |
| `g331g` PBE (108 atoms, Γ, gam) | 1.001–1.007 (G4p) | not measured |
| `b12` HSE06 and PBE (12 atoms, std) | 2.70× and 1.39×, carried forward across gates (above) | 0.999 and 0.998–1.003 (F3, F3p) |

- **Runs** are in `~/vasp-runs/v0.8`, copied to Scratch. The extracts above are versioned
  in `docs/data/`, generated by the workspace's `tools/extract08b.py`.

### 2.3 v0.8c (19 Nov 2026)

**Result.** These runs used one M3 Max at eight ranks, with three blocks per case
(`b12` HSE06: one pair). S is C plus the FFT library selection (#47).
- **On the two Γ-point TiO2 HSE06 workloads** (`g331g`, and `v331` with its O vacancy;
  2 SCF steps plus forces, VASP's `LOOP+`), S ran:
  - 1.160–1.169× as fast as C, v0.8b's configuration;
  - 1.168–1.176× as fast as A, the v0.5 OpenBLAS/FFTW start.
- **On `g331g` PBE (gam),** S ran 1.057–1.059× as fast as C.
- **On `vasp_std`:**
  - **Co3O4 (`c14`) PBE:** 1.137–1.153× as fast as C. All of its 3D plan requests are
    on the listed 48×48×48 grid.
  - **Co3O4 HSE06:** level with C (0.996–1.002). Its exchange grid, 36×36×36, isn't
    listed, and the listed grid has 0.18% of its plan requests.
  - **The `b12` controls:** level with C (0.990–1.000 on PBE; 1.000 on the one HSE06
    pair). None of its grids is listed, and S took no plan from the selected library.
- **Every gate passed** (H1, H2, P1, B12, C14). S replaces C, and the two complex-grid
  entries stay in the selection.
- **A was run only on the two gam HSE06 cases.** This stage doesn't compare S with A on
  PBE, on `b12` or on Co3O4.

**The chain.** One chain (`tools/night08c.zsh`) ran on 19 Nov from 13:54 to 23:47 UTC: 2
census runs, 44 gate runs and 1 probe. All 47 completed, with evidence `COMPLETE`. No
stop rule applied.
- **Times** are `LOOP+`, in seconds. "X over Y" is Y's time over X's within a block (one
  run of each build), so above 1 means X is faster.
- **Per-run data:** [`docs/data/v0.8c-runs.tsv`](data/v0.8c-runs.tsv) gives case,
  manifest, block, position, `LOOP+`, elapsed time, host load and flags, what the run
  declares about the selection, and the `compare_runs.py` result.
  [`docs/data/v0.8c-observables.tsv`](data/v0.8c-observables.tsv) gives the observables
  comparisons.
- **The gates were evaluated by one script** (`tools/gates08c.py`), after run 46 and
  again by v0.8d's hand-over driver before it started anything. Both gave the verdicts
  below.

**Numerical checks.** One comparison per gate run: each with its rotation's first C run,
and that run with the rotation's first other run (44). The probe was compared with
v0.8b's probe on R (1).
- **`compare_runs.py`** (`--fixed-work` for HSE06): all 45 are `CPU A/B consistent`.
  - **Largest differences:** |ΔTOTEN|/N 8.3e-10 eV/atom (`b12` HSE06) and 9.3e-11
    (H2), and 0 at the printed precision elsewhere; force 1e-6 eV/Å (H1); stress 1e-5 kB
    (P1).
  - **C and S use different FFT plans,** so they weren't expected to be bit-identical.
    The differences above are what was found.
- **`compare_observables.py pair`**, on the same 45 comparisons: every difference is 0
  at the printed resolution (1e-4 eV for eigenvalues, 1e-3 μB for moments).
  - **Site moments compared:** 108 on `g331g`, 107 on `v331`, 14 on `c14`.
  - **Build pairs covered:**
    - on `g331g`: A–C and C–S on HSE06 (H1); C–S on PBE (P1);
    - on `v331`: A–C and C–S on HSE06 (H2);
    - on `b12` and on `c14`: C–S on PBE and on HSE06;
    - on `s221`: R–S on HSE06 (the probe);
    - plus C–C repeats in every rotation of more than one pair.

#### Gates: the FFT library selection (#47)

| Gate | Case | Mean ± SD (s), n = 3 | Per block | Verdict |
| --- | --- | --- | --- | --- |
| H1 | `g331g` HSE06 fixed work (gam) | A 740.8 ± 0.2; C 734.6 ± 1.7; S 631.8 ± 2.0 | S over C 1.1599, 1.1596, 1.1686; S over A 1.1685, 1.1722, 1.1764 | pass |
| H2 | `v331` HSE06 fixed work (gam) | A 730.8 ± 1.6; C 724.0 ± 0.6; S 622.5 ± 1.1 | S over C 1.1643, 1.1619, 1.1628; S over A 1.1743, 1.1748, 1.1728 | pass |
| P1 | `g331g` PBE (gam) | C 429.1 ± 0.3; S 405.5 ± 0.4 | S over C 1.0572, 1.0583, 1.0593 | pass |
| B12 | `b12` PBE (std) | C 18.49 ± 0.05; S 18.60 ± 0.13 | S over C 0.9916, 0.9902, 1.0003 | pass |
| B12 | `b12` HSE06 fixed work (std) | C 1,946.0; S 1,945.5 (n = 1) | S over C 1.0003 | pass |
| C14 | `c14` PBE (std) | C 25.48 ± 0.10; S 22.27 ± 0.13 | S over C 1.1366, 1.1431, 1.1533 | pass |
| C14 | `c14` HSE06 fixed work (std) | C 1,161.7 ± 1.8; S 1,162.2 ± 2.0 | S over C 1.0000, 1.0023, 0.9965 | pass |

- **#47 passes on `vasp_gam`** (H1, H2, P1, B12), so S replaces C.
  - **The rule for H1 and H2:** S at least 3% faster than C in every block, and no
    slower than A. S is 16.0–16.9% faster than C and 16.8–17.6% faster than A.
  - **C against A** in the same blocks: 1.007–1.011 (v0.8b's F1 and F2 gave
    1.003–1.014).
- **The complex-grid entries stay** (C14 passes).
- **B12's HSE06 control** differs by 0.03%. §1 asked for two more pairs above 1%.
- **Against the expectation** (§1: 14–19% at face value, 8–18% as the working
  estimate): on gam HSE06, S's time is 13.8–14.4% below C's.
- **Host:** 37 of the 47 runs have a foreign process at 30% CPU or more in the snapshot
  before or after them.
  - **Spotlight's indexer** (`mds_stores`) is in the snapshot before 30 runs, as at
    v0.8b's run boundaries.
  - **The others:** `mediaanalysisd` (H1's last block), `AddressBookSourceSync` and
    `contactsd` (H2's second and third blocks), `corespotlightd` (H2's third block),
    the photo library daemons, `mobileassetd`, `mds` and `deleted_helper` (`c14` PBE), and a
    Python process before `b12` PBE's second run. Each run's flags are in the runs
    extract.
  - **Spread:** every build's SD is at most 0.31% on the runs of 400 s or more. On the
    18–25 s runs it is 0.3–0.7% (0.05–0.13 s).

#### The selection in the runs

All 22 runs on S or SP declare the selection file's digest (`670a6eea9354…`), with 0
fallbacks over the 8 ranks. Rank 0's plan requests:

| Case | Kind | Taken from the selected library | All requests of that kind |
| --- | --- | --- | --- |
| `g331g` HSE06 | r2c; c2r | 141,448; 144,148 | all |
| `v331` HSE06 | r2c; c2r | 139,834; 142,508 | all |
| `g331g` PBE | r2c; c2r | 8,490; 10,090 | all |
| `c14` PBE | complex 3D | 19,262 | 19,262 |
| `c14` HSE06 | complex 3D | 4,700 | 2,592,972 |
| `s221` HSE06 probe | complex 3D | 5,752,998 | 5,756,150 |
| `b12` PBE; HSE06 | complex 3D | 0; 0 | 24,780; 8,170,964 |

- **The serving rule held:** the selected library served requests on `g331g`, `v331`,
  `c14` and `s221`, and none on `b12`.
- **A and C runs** declare no selection.

#### The replays against VASP

§1's amendment gives the three replays' verdicts, and every median is in
[`docs/data/v0.8c-fft-replays.tsv`](data/v0.8c-fft-replays.tsv). This table sets each
replay figure beside the measured one.
- **Replay figure:** rank 0's count of plans taken from the selected library, times the
  replay's median difference per call between ArmPL and the NEON FFTW PATIENT plan (8
  processes, 64 buffers in turn, refill after execution). In the profiled runs, VASP
  executed each of these plans once.
- **Measured figure:** the difference of the two builds' mean `LOOP+`. C and S differ
  only in the selection.

| Case | Plans from the selected library, rank 0 | Replay: time saved | VASP: C minus S |
| --- | --- | --- | --- |
| `g331g` HSE06 | 285,596 (r2c and c2r) | 108.0 s | 102.8 s (H1) |
| `v331` HSE06 | 282,342 | 106.7 s | 101.5 s (H2) |
| `g331g` PBE | 18,580 | 22.9 s | 23.6 s (P1) |
| `c14` PBE | 19,262 (complex) | 1.8 s | 3.2 s (C14) |
| `c14` HSE06 | 4,700 | 0.4 s | −0.5 s (C14; the SDs are 2 s) |
| `s221` HSE06 probe | 5,752,998 | 1,314 s | 1,237 s (R minus S, one run each) |

- **On the three gam cases and the probe,** the measured difference is within 6% of the
  replay figure.
- **On Co3O4 PBE,** VASP gained more than the replay figure (3.2 s against 1.8 s).
- **Per execute, in VASP:** S's profiled HSE06 run (below) has the 70×70×60 transforms
  at 0.71 ms (r2c) and 0.69 ms (c2r) in rank 0. The replay's NEON PATIENT medians are
  0.69 and 0.72 ms.
- **The HSE06 rows** use the exchange-grid medians for every plan and the PBE row the
  orbital-grid ones. The complex rows average the two signs.

#### Census (S0)

Rank 0's profile of the two untimed runs on SP
([`docs/data/v0.8c-census.tsv`](data/v0.8c-census.tsv)). Profiling adds time to every
call, so the seconds of the very frequent calls are upper bounds for an unprofiled run.

| Rank 0 | `g331g` HSE06 fixed work | `g331g` PBE |
| --- | --- | --- |
| `LOOP+` | 638.4 s | 405.8 s |
| FFT executes | 285,944 in 201.7 s | 20,176 in 30.0 s |
| DGEMV on at most 16,384 elements | 51,710,400 calls in 33.5 s | none |
| DGEMV on larger matrices | 371,088 calls in 26.3 s | 3,395,520 calls in 253.3 s |
| DGEMM | 730,940 calls in 33.4 s | 59,974 calls in 27.6 s |

- **FFT:** on HSE06, 98.4% of the FFT time is on the exchange grid (283,704 executes at
  70×70×60). The kinds the cache doesn't keep, the batched 1D transforms, take 0.3 s on
  HSE06 and 1.2 s on PBE.
- **Small DGEMV:** all 51.7 million calls are the exchange augmentation's, on 324×9 and
  324×25 matrices at unit stride (`calc_dllmm_trans`, `rholm_kernel`), at 0.49–0.88 µs
  each under profiling. v0.8d's fast path (#48) addresses them. Its replay criterion
  and gates were recorded in §1 before its replay.
- **Large DGEMV:** the projector calls (`vnlac0`, `proj1`), on 21,108×18 and 21,108×8
  matrices at 27–165 µs each. On PBE they take 62% of rank 0's `LOOP+`. They are above
  the route's 1 MiB bound, so they go to OpenBLAS (§2.1). No change is proposed for
  them.
- **DGEMM:** the largest shares are the 25×64×2,137 and 2,137×64×25 products on HSE06
  (`rpromu_hf`, `racc0mu_hf`), and the 504×8×5,278 and 5,278×8×504 ones on PBE (`orth1`,
  `eddav`). No change is proposed.

#### The `s221` probe on S (not a gate)

`Pc-s221` is the 48-atom HSE06 probe (1 SCF step plus forces) on S. Its partner is
v0.8b's `P-s221` on R, v0.8a's configuration.

| | R (`P-s221`) | S (`Pc-s221`) | S over R |
| --- | --- | --- | --- |
| `LOOP+` | 9,260.3 s | 8,023.7 s | 1.154 |
| SCF step (`LOOP`) | 4,362.2 s | 3,659.7 s | 1.192 |
| Exchange forces (`FORHF`) | 4,888.8 s | 4,354.7 s | 1.123 |

- **A probe figure:** one run per build, in different sessions (04:30 and 21:33 UTC on
  19 Nov). `mds_stores` was at 34% CPU in the snapshot before `Pc-s221`.
- **R against C:** they differ only in the r2c/c2r plan cache, and `s221` requests no
  such plan.
- **Agreement:** TOTEN is the same to the printed digits (−531.23926097 eV), and the
  pair is `CPU A/B consistent`.
- **Projection for v0.8e, not a measurement:** a fixed-work run (2 SCF steps plus
  forces) on S would take about 3.2 h, against about 3.8 h on R.

#### The v0.8c configuration: S

S is C plus the FFT library selection (commit `80f199c`; manifests `v08c1`, `v08c1g`;
selection file `select-m3max-v1.txt`, sha256 `670a6eea…`). It passes every v0.8c gate
and replaces C for v0.8d.

| Case | S over A (v0.5 start), per block | S over C, per block |
| --- | --- | --- |
| `g331g` HSE06 (108 atoms, Γ, gam) | 1.168–1.176 (H1) | 1.160–1.169 (H1) |
| `v331` HSE06 (O vacancy, Γ, gam) | 1.173–1.175 (H2) | 1.162–1.164 (H2) |
| `g331g` PBE (108 atoms, Γ, gam) | not measured here (C over A was 1.001–1.007 in v0.8b's G4p) | 1.057–1.059 (P1) |
| `b12` HSE06 and PBE (12 atoms, std) | 2.70× and 1.39×, carried forward across gates (§2.2) | 1.000 (one pair) and 0.990–1.000 (B12) |
| `c14` PBE (Co3O4, 14 atoms, std) | not measured: A hasn't run on `c14` | 1.137–1.153 (C14) |
| `c14` HSE06 fixed work | not measured | 0.996–1.002 (C14) |

- **The selection file is this machine's.** Its six problems were chosen from replays
  on the M3 Max. Another host needs its own replays and file.
- **Runs** are in `~/vasp-runs/v0.8`, copied to Scratch. The extracts above are versioned
  in `docs/data/`, generated by the workspace's `tools/extract08c.py`.

### 2.4 v0.8d (19–20 Nov 2026)

**Result.** These runs used one M3 Max at eight ranks, with three pairs per case. T is S,
v0.8c's configuration, plus the tiny-DGEMV fast path in its `kernel` mode (#48).
- **On HSE06 fixed work** (2 SCF steps plus forces, VASP's `LOOP+`), T ran:
  - 1.048–1.050× as fast as S on `b12` (12-atom TiO2, `vasp_std`);
  - 1.044–1.051× as fast as S on `g331g` (108-atom TiO2 at Γ, `vasp_gam`);
  - 1.026–1.031× as fast as S on Co3O4 (`c14`, `vasp_std`).
- **On PBE,** T is level with S: 0.998–1.001 on `b12` and 1.000–1.011 on `g331g`. The
  fast path serves no call there.
- **Every gate passed** (D1, D2, D4, D3), so T replaces S for v0.8e.
- **Stock `vasp_gam` equals A,** the v0.5 start (check E): stock over A is 1.005 and 0.997
  on HSE06, and 0.999 and 1.000 on PBE. A stays the gam baseline.
- **A and T weren't run in one rotation.** Across two steps of this session, A's mean
  over T's is 1.225 on `g331g` HSE06 and 1.072 on `g331g` PBE (last table).

**The session** ran unattended, as approved on 19 Nov. A detached driver
(`tools/auto08d.zsh`) made the hand-over, with its rules fixed in §1:
- **After v0.8c's chain ended** (23:47 UTC), it applied v0.8c's gates again (all pass).
- **Before any VASP run,** it ran `make test` on `2f0136d` (passes) and the two replays
  below (23:49–23:53 UTC).
- **It built T** from `2f0136d` in replay 1's mode (manifests `v08d1`, `v08d1g`). All 11
  launch preflights passed.
- **The chain** (`tools/night08d.zsh`) ran from 19 Nov 23:53 to 20 Nov 08:27 UTC: 42
  runs, all completed. No stop rule applied, and the 10:00 UTC deadline wasn't reached.
- **Times** are `LOOP+`, in seconds. "X over Y" is Y's time over X's within a pair (one
  run of each build), so above 1 means X is faster.
- **Per-run data:** [`docs/data/v0.8d-runs.tsv`](data/v0.8d-runs.tsv) gives case,
  manifest, pair, position, `LOOP+`, elapsed time, host load and flags, what the run
  declares about the selection and the fast path, and the `compare_runs.py` result.
  [`docs/data/v0.8d-observables.tsv`](data/v0.8d-observables.tsv) gives the observables
  comparisons.

#### Replay 1: the variant

Weighted time per call (W, with VASP's call mix), 8 processes, through libvmb's own
`dgemv_`. Every median is in [`docs/data/v0.8d-replays.tsv`](data/v0.8d-replays.tsv).

| Calls | Variant | W warm (µs) | Over Accelerate, warm | W cold (µs) | Over Accelerate, cold |
| --- | --- | --- | --- | --- | --- |
| Strided by 2 (`vasp_std`) | Accelerate (path off) | 0.637 | — | 2.509 | — |
| | `destride` | 0.851 | 1.337 | 2.749 | 1.095 |
| | `kernel` | 0.412 | 0.647 | 2.383 | 0.950 |
| Unit stride (`vasp_gam`) | Accelerate (path off) | 0.462 | — | 2.480 | — |
| | `destride` | 0.471 | 1.019 | 2.494 | 1.006 |
| | `kernel` | 0.305 | 0.660 | 2.251 | 0.908 |

- **Verdict, by the criterion fixed in §1:** the strided candidate is the kernel, and it
  passes (0.647 warm against 0.70; 0.950 cold against 1.00). The kernel passes on unit
  stride too (0.660 against 0.85; 0.908 against 1.00). So T's mode is `kernel`.
- **Exactness:** every row of the replay is exact.
- **Destriding loses** to Accelerate's own strided call in this replay, by 34% warm.
- **The kernel is slower on some shapes.** Warm, on the unit-stride N 324×25 call it
  takes 0.517 µs against Accelerate's 0.394 µs. Cold, it is 1–10% slower on four of the
  eight shapes. The weighted figures decide, and they pass.

#### Replay 2: ArmPL's plan flags

ArmPL planned once with `FFTW_ESTIMATE`, `FFTW_MEASURE` and `FFTW_PATIENT` on `b12`'s and
`g331s`'s complex grids (8 processes, 64 buffers in turn).
- **MEASURE and PATIENT plans are slower than ESTIMATE ones** on all four grids, with
  either refill order: by 1.4–6.1% (MEASURE) and 0.9–5.4% (PATIENT).
- **Reading, as fixed in §1:** neither is at least 5% faster on an exchange grid, so no
  follow-up. VASP's `FFTW_ESTIMATE` stays.

#### Gates: the tiny-DGEMV fast path (#48)

| Gate | Case | Mean ± SD (s), n = 3 | T over S, per pair | Verdict |
| --- | --- | --- | --- | --- |
| D1 | `b12` HSE06 fixed work (std) | S 1,946.4 ± 0.4; T 1,855.6 ± 1.7 | 1.0487, 1.0498, 1.0483 | pass |
| D2 | `g331g` HSE06 fixed work (gam) | S 634.8 ± 1.2; T 606.7 ± 1.2 | 1.0505, 1.0450, 1.0437 | pass |
| D4 | `b12` PBE (std) | S 18.52 ± 0.05; T 18.53 ± 0.07 | 0.9976, 1.0006, 0.9992 | pass |
| D4 | `g331g` PBE (gam) | S 404.5 ± 1.2; T 403.0 ± 2.4 | 0.9999, 1.0109, 1.0010 | pass |
| D3 | `c14` HSE06 fixed work (std) | S 1,162.1 ± 3.6; T 1,130.9 ± 0.2 | 1.0314, 1.0258, 1.0255 | pass |

- **#48 passes,** so T replaces S for v0.8e (`v08d1`, `v08d1g`).
  - **The rules:** D1 needs T at least 3% faster than S in every pair. D2, D4 and D3 need
    T within 3% of S in every pair.
  - **D1's gate was applied by the chain** (`tools/gate08c.py`) before any later T step
    ran. The others were evaluated after the chain, from the runs extract.
- **Against the expectation** (§1: about 6–10% on `b12` HSE06 and about 2% on `g331g`
  HSE06): T is 4.8–5.0% and 4.4–5.1% faster.
- **Host:** D1's six runs have no flag. All 32 other runs have Spotlight
  (`spotlightknowledged`, `mds_stores` or `mds`) at 30% CPU or more in a boundary
  snapshot.
  - **Other flagged processes:** `AddressBookSourceSync`, `mediaanalysisd`,
    `assistant_service`, `mobileassetd`, `FPCKService`, `deleted`, `deleted_helper`,
    `triald_system` and `launchd`. Each run's flags are in the runs extract.
  - **Spread:** every build's SD is at most 0.31% on the gate runs of 400 s or more,
    except T on `g331g` PBE (0.60%). On the 18.5 s runs it is 0.3–0.4%.
  - **`g331g` PBE varied more than in v0.8c:** S ran 403.2–405.4 s and T 400.6–405.5 s.
    In P1 each build stayed within 0.8 s.

**Numerical checks.** One comparison per run: each with its rotation's first run, and
that run with the rotation's second.
- **`compare_runs.py`** (`--fixed-work` for HSE06), on the 30 gate runs: all are
  `CPU A/B consistent`.
  - **Largest differences:** |ΔTOTEN|/N 1.7e-9 eV/atom (D1) and 9.3e-11 (`g331g` PBE),
    and 0 at the printed precision elsewhere; force 1e-6 eV/Å (D2); stress 1e-5 kB
    (`g331g` PBE).
  - **T and S weren't expected to be bit-identical,** because the kernel sums in its own
    order. What was found: TOTEN is the same at the printed precision on `g331g` HSE06,
    `c14` HSE06 and `b12` PBE. On `b12` HSE06 its last printed digit varies as much
    within a build as between them (S −132.25896792, …794, …795; T …793, …794, …794).
    On `g331g` PBE both builds print −966.00198170 and …171.
- **`compare_observables.py pair`**, on the same 30 comparisons: every difference is 0
  at the printed resolution (1e-4 eV for eigenvalues, 1e-3 μB for moments).
  - **Site moments compared:** 108 on `g331g`, 14 on `c14`.
  - **Build pairs covered:** S–T on all five cases, plus S–S repeats.
- **Check E's eight comparisons** (A–K and A–A on `g331g`):
  - **`compare_runs.py` prints `FAILED` for the six with a stock run.** The one problem
    it lists is the missing backend report: stock VASP has no libvmb to write one.
  - **The differences it reports:** |ΔTOTEN|/N at most 9.3e-11 eV/atom and force at most
    1e-6 eV/Å. The observables agree in all eight (108 sites).

#### The fast path in the runs

Every S and T run (30) declares the selection's digest with 0 fallbacks. Every T run
declares the mode `kernel`.

| Case | Calls the path served, rank 0 | Over the 8 ranks |
| --- | --- | --- |
| `b12` HSE06 | 330,946,560: every strided call | 2,426,941,440 |
| `g331g` HSE06 | 51,710,400: every unit-stride call under 1 MiB | 409,546,368 |
| `c14` HSE06 | 123,031,552: every strided call | 896,544,768 |
| `b12` PBE, `g331g` PBE | 0 | 0 |

- **The rule held:** every T run on HSE06 shows calls served by the path.
- **Not served:** the unit-stride calls under 1 MiB on `vasp_std` (rank 0: 66,288 on
  `b12` HSE06, 59,920 on `c14` HSE06, 512,640 on `b12` PBE). Their shapes weren't
  examined.

#### The replay against VASP

- **Replay figure:** the calls the path served in rank 0, times the replay's weighted
  saving per call (Accelerate minus kernel), warm and cold.
- **Measured figure:** the difference of the two builds' mean `LOOP+`. S and T differ
  only in the path.

| Case | Calls served, rank 0 | Replay: warm; cold | VASP: S minus T | VASP, per call |
| --- | --- | --- | --- | --- |
| `b12` HSE06 (strided) | 330,946,560 | 74.3 s; 41.8 s | 90.8 s | 0.27 µs |
| `g331g` HSE06 (unit stride) | 51,710,400 | 8.1 s; 11.8 s | 28.1 s | 0.54 µs |
| `c14` HSE06 (strided) | 123,031,552 | 27.6 s; 15.5 s | 31.2 s | 0.25 µs |

- **VASP gained more than the replay figure in every case:** 1.22× and 1.13× the warm
  figure on the two `vasp_std` cases, and 3.5× on `vasp_gam`.
- **This isn't explained.** v0.8c's census timed these calls at 33.5 s in rank 0 on
  `g331g` HSE06, under profiling, and T saves 28.1 s there. No profiled T run exists, so
  where the rest of the saving comes from wasn't measured.
- **The weights are TiO2's call mix.** Co3O4's wasn't counted.

#### Check E: stock `vasp_gam` against A

| Case | A (s) | Stock, K (s) | K over A, per pair |
| --- | --- | --- | --- |
| `g331g` HSE06 fixed work | 746.0, 740.3 | 742.2, 742.6 | 1.0052, 0.9969 |
| `g331g` PBE | 432.0, 431.7 | 432.4, 431.6 | 0.9991, 1.0003 |

- **No pair differs by more than 1%,** so the series' gam speedups aren't also reported
  against stock (§1's rule). A stays the baseline.
- **v0.7's E3** found the same for `vasp_std` PBE (within 0.5%).

#### Check L

Check L ran (four runs, all complete). Its result isn't reported or used: `LREAL` is the
VASP user's choice, and the series' inputs are unchanged.

#### The v0.8d configuration: T

T is S plus the tiny-DGEMV fast path in mode `kernel` (commit `2f0136d`, built with
`DGEMV_TINY_DEFAULT=3` and this machine's selection file; manifests `v08d1`, `v08d1g`).
It passes every v0.8d gate and replaces S for v0.8e.

| Case | T over A (v0.5 start) | T over S, per pair |
| --- | --- | --- |
| `b12` HSE06 (12 atoms, std) | about 2.83×, not measured in one session: 2.70× carried forward across gates (§2.3), times D1's ratio | 1.048–1.050 (D1) |
| `b12` PBE | 1.39×, carried forward across gates | 0.998–1.001 (D4) |
| `g331g` HSE06 (108 atoms, Γ, gam) | 1.225 across steps: A 743.2 s (E), T 606.7 s (D2) | 1.044–1.051 (D2) |
| `g331g` PBE | 1.072 across steps: A 431.9 s (E), T 403.0 s (D4) | 1.000–1.011 (D4) |
| `c14` HSE06 (Co3O4, 14 atoms, std) | not measured: A hasn't run on `c14` | 1.026–1.031 (D3) |
| `v331` HSE06, `c14` PBE, `s221` HSE06 | not measured on T | not measured on T |

- **"Across steps"** sets the means of two steps of this one session side by side. They
  aren't pairs of one rotation. v0.8e measures A against T in one rotation per case.
- **The mode is this machine's replay result.** Another host needs its own replay.
- **Runs** are in `~/vasp-runs/v0.8`, copied to Scratch. The extracts above are versioned
  in `docs/data/`, generated by the workspace's `tools/extract08d.py`.

### 2.5 v0.8e (from 20 Nov 2026)

Step 0 and block 1 of the series are done. Block 2 (`s221`) started on 21 Nov 2026 and
is running.

#### Step 0: readiness (20 Nov 2026)

No timed run. Every item of §1's step 0 is done.
- **The chain script** (`tools/series08.zsh`) uses T's manifests and checks every B run
  as §1 fixes: the declaration, the selection's digest with 0 fallbacks, the serving
  rule, the mode `kernel` and, on HSE06, calls served by the fast path. The earlier
  version is kept as `series08-v08b.zsh`.
- **The driver** (`tools/auto08e.zsh`) starts block 2 after block 1 only when block 1's
  chain ended normally and no B run failed a declaration check. Its dry runs behave so on
  four fabricated outcomes.
- **The runner's preflight** (`--dry-run`) passes for all 24 launch kinds of the chain (6
  systems, PBE and HSE06, A and B) and for the profiled run.
- **The profiling relink of T** (`relink-v08d1p-gam`, manifest `v08d1gp`) is built from
  `d229859`, whose library sources have T's digest (`7d46f3b7…`), with T's selection
  file and mode.
- **One launch was refused** by the launcher's ledger budget, which the census script
  hadn't set. No VASP process started and nothing was written. The run was then launched
  with the budget set.

#### Census: T beside S on `g331g` HSE06

`N-g331g-hse-T` is one profiled run of T (10:15–10:26 UTC, complete, evidence
`COMPLETE`). Its partner is v0.8c's profiled run of S, `N-g331g-hse` (19 Nov). Both are
untimed single runs, a day apart. Rank 0's profile of the T run is in
[`docs/data/v0.8e-census.tsv`](data/v0.8e-census.tsv), and S's in `v0.8c-census.tsv`.

| Rank 0 | S (`v08c1gp`) | T (`v08d1gp`) | S minus T |
| --- | --- | --- | --- |
| `LOOP+` | 638.4 s | 628.6 s | 9.8 s |
| The two SCF steps (`LOOP`) | 408.2 s | 414.0 s | −5.8 s |
| Exchange forces (`FORHF`) | 218.2 s | 202.4 s | 15.7 s |
| DGEMV on at most 16,384 elements: 51,710,400 calls | 33.5 s | 17.4 s | 16.1 s |
| DGEMV on larger matrices: 371,088 calls | 26.3 s | 27.0 s | −0.7 s |
| DGEMM: 730,940 calls | 33.4 s | 34.6 s | −1.2 s |
| FFT executes: 285,944 | 201.7 s | 203.5 s | −1.9 s |
| `LOOP+` outside the profiled calls | 343.5 s | 346.1 s | −2.6 s |

- **The path changes only what it serves.** Every call count is the same in both runs.
  T declares the mode `kernel` and 51,710,400 calls served in rank 0 (409,546,368 over the
  ranks), with the selection's digest and 0 fallbacks. TOTEN is unchanged.
- **The tiny calls, per call inside VASP,** against the replay's warm medians (§2.4):

  | Call (unit stride) | Calls, rank 0 | Accelerate: VASP; replay | Kernel: VASP; replay |
  | --- | --- | --- | --- |
  | N 324×9 | 24,364,800 | 0.550; 0.426 µs | 0.251; 0.221 µs |
  | N 324×25 | 12,182,400 | 0.879; 0.394 µs | 0.582; 0.517 µs |
  | T 324×9 | 10,108,800 | 0.490; 0.454 µs | 0.179; 0.171 µs |
  | T 324×25 | 5,054,400 | 0.878; 0.812 µs | 0.475; 0.461 µs |

  - **The kernel takes about what the replay measured:** 0.34 µs per call on average in
    VASP, against 0.31 µs.
  - **Accelerate takes more in VASP than in the replay:** 0.65 µs on average against
    0.46 µs, and 2.2× the replay's time on the N 324×25 call. On that call the kernel
    lost in the replay and wins in VASP.
- **What this explains of §2.4's open point.** There, T saved 28.1 s per run and the
  replay figure was 8.1 s.
  - **Inside the calls,** the saving is 16.1 s under profiling.
  - **About 12 s isn't located.** The two profiled runs differ by 9.8 s in `LOOP+`, less
    than the 28.1 s of the unprofiled pairs. Profiling adds about 22 s to T (628.6 s
    against 606.7 s in D2) and 4–7 s to S (638.4 s against 631.8–634.8 s). No cause was
    tested.
- **The other families differ by 1–2 s** between these two single runs. The SCF steps
  are 5.8 s slower in the T run, where D2's unprofiled pairs have them 6.6 s faster.
- **Verdict:** nothing here gives a reason to change the configuration. The series runs
  on T as recorded.

#### Where the fast path's gain sits

VASP's own timers in v0.8d's unprofiled gate runs (means of the three runs per build;
`docs/data/v0.8d-runs.tsv` lists the runs). "After the steps" is `LOOP+` minus `LOOP`,
which is the exchange forces and the rest of the force step.

| Case | SCF steps, S; T (s) | T over S | After the steps, S; T (s) | T over S | Fixed work, T over S |
| --- | --- | --- | --- | --- | --- |
| `b12` HSE06 (std) | 1,195.8; 1,160.5 | 1.030 | 750.6; 695.1 | 1.080 | 1.049 |
| `g331g` HSE06 (gam) | 406.8; 400.3 | 1.016 | 228.0; 206.4 | 1.105 | 1.046 |
| `c14` HSE06 (std) | 690.4; 675.9 | 1.022 | 471.7; 455.1 | 1.037 | 1.028 |

- **The gain is larger in the force step than in the SCF steps** in all three cases.
- **Fixed work weights the force step heavily:** it is 2 SCF steps plus forces, and a
  converged run computes the forces once.
- **Projection, not a measurement:** at 20 SCF steps plus forces, with each step costing
  what the fixed-work steps cost, T over S would be 1.033 (`b12`), 1.021 (`g331g`) and
  1.023 (`c14`). The converged runs (#30) measure time to solution.

#### The series (20–22 Nov 2026)

The 72 runs of both blocks: block 1 ran the first five systems, block 2 `s221`. `b12` PBE
was run again twice afterwards (below).

A B B A A B, n = 3 each, PBE then HSE06 fixed work per system, in two chains back to
back: block 1 from 20 Nov 18:18 to 21 Nov 11:07 UTC (16.8 h, projected 17 h), and block 2
from then to 22 Nov 17:18 UTC (30.2 h, projected 28–37 h). A is the v0.5 OpenBLAS
start and B is T. Times are `LOOP+` in seconds, mean ± SD. The speedup is mean A over
mean B, with the three pair ratios (runs 1/2, 4/3, 5/6) and the same ratio on whole-job
elapsed time beside it. Data: `docs/data/v0.8e-summary.tsv`, `v0.8e-runs.tsv`,
`v0.8e-observables.tsv` and `v0.8e-fold.tsv`.

| System | Functional | A (s) | B (s) | Speedup | Per pair | Whole job |
| --- | --- | --- | --- | --- | --- | --- |
| `b12` (12 atoms, std, 6×6×4) | PBE, second rerun (`Sr2`, 22 Nov) | 25.82 ± 0.06 | 18.53 ± 0.07 | **1.39×** | 1.386, 1.401, 1.393 | 1.36× |
| `b12` | PBE, first rerun (`Sr`, iCloud sync; below) | 25.96 ± 0.19 | 18.64 ± 0.13 | 1.39× | 1.397, 1.381, 1.400 | 1.35× |
| `b12` | PBE, the series' set (disturbed; below) | 28.38 ± 0.28 | 20.00 ± 0.65 | 1.42× | 1.378, 1.412, 1.471 | 1.38× |
| `b12` | HSE06 | 5,247.5 ± 19.3 | 1,859.5 ± 6.8 | **2.82×** | 2.838, 2.824, 2.805 | 2.82× |
| `g331s` (108 atoms, Γ, std) | PBE | 973.2 ± 0.3 | 954.1 ± 0.5 | **1.02×** | 1.020, 1.020, 1.020 | 1.02× |
| `g331s` | HSE06 | 1,915.4 ± 2.9 | 1,031.0 ± 2.7 | **1.86×** | 1.863, 1.855, 1.856 | 1.85× |
| `g331g` (108 atoms, Γ, gam) | PBE | 429.4 ± 2.7 | 405.5 ± 0.2 | **1.06×** | 1.054, 1.066, 1.057 | 1.06× |
| `g331g` | HSE06 | 741.8 ± 1.9 | 604.5 ± 0.6 | **1.23×** | 1.224, 1.226, 1.232 | 1.22× |
| `v331` (O vacancy, 107 atoms, Γ, gam) | PBE | 474.7 ± 1.3 | 446.5 ± 1.1 | **1.06×** | 1.069, 1.060, 1.061 | 1.06× |
| `v331` | HSE06 | 730.6 ± 3.1 | 597.9 ± 1.8 | **1.22×** | 1.223, 1.220, 1.222 | 1.22× |
| `c14` (Co3O4, 14 atoms, std, 4×4×4) | PBE | 28.13 ± 0.26 | 22.23 ± 0.08 | **1.27×** | 1.274, 1.254, 1.267 | 1.24× |
| `c14` | HSE06 | 2,390.7 ± 11.3 | 1,132.6 ± 1.6 | **2.11×** | 2.099, 2.109, 2.124 | 2.11× |
| `s221` (48 atoms, std, 3×3×4) | PBE | 328.4 ± 0.4 | 310.0 ± 0.9 | **1.06×** | 1.059, 1.062, 1.057 | 1.06× |
| `s221` | HSE06 | 24,196.4 ± 64.4 | 11,343.5 ± 19.0 | **2.13×** | 2.127, 2.140, 2.133 | 2.13× |

- **All 72 runs completed** and no system's step stopped.
- **Every pair is `CPU A/B consistent`.** The largest |ΔTOTEN|/N is 1.7e-9 eV/atom
  (`b12` HSE06). The observables agree within 1 meV and 0.001 μB in every pair.
- **Every B run declared what §1 fixes:** T's configuration, the selection's digest with
  0 fallbacks, and the mode `kernel`. The gam runs show real-to-complex cache hits.
- **A agrees with §2.1's A** on the four systems run there (`g331s` 970–974 and
  1,911–1,919 s, `g331g` HSE06 742–744 s, `v331` 474–475 and 729–732 s, `b12` HSE06
  5,245–5,271 s). **T agrees with §2.4's gates** on `b12` HSE06 (1,855.6 s), `g331g`
  (403.0 and 606.7 s) and `c14` HSE06 (1,130.9 s).
- **Against the projections in §1:** T on `g331s` HSE06 is 1,031 s (projected about
  1,000 s), and A on `c14` HSE06 is 2.11× T (projected 1.8–2.7×). On `s221` HSE06, T takes
  3.15 h a run (projected about 3.1 h) and A 2.13× that (projected 2.0–2.8×).

**The serving rules held.** Sums over the 8 ranks of each B run; the three B runs of a
set give the same counts.

| System | Selected library, PBE | Selected library, HSE06 | Fast path, HSE06 |
| --- | --- | --- | --- |
| `b12` | 0 | 0 | 2,426,941,440 |
| `g331s` | 0 | 0 | 819,092,736 |
| `g331g` | 148,512 | 2,262,088 | 409,546,368 |
| `v331` | 164,601 | 2,243,782 | 401,718,660 |
| `c14` | 153,096 | 35,698 | 896,544,768 |
| `s221` | 0 | 71,802,864 | 11,649,318,912 |

The fast path served no call on any PBE run. None of `s221`'s PBE grids is listed, so its
PBE runs aren't checked for requests (§1).

**Observables.** A and B give the same values at the resolution read (1e-4 eV, 1e-3 μB).

| System | Functional | Highest occupied (eV) | Gap (eV) | Total moment (μB) | Largest site moments (site: μB) |
| --- | --- | --- | --- | --- | --- |
| `b12` | PBE | 1.8495 | 2.1108 | — | — |
| `b12` | HSE06 | 0.8848 | 3.7439 | — | — |
| `g331s` | PBE | 1.8142 | 2.1434 | 0.000 | — |
| `g331s` | HSE06 | 0.8503 | 3.7848 | 0.000 | — |
| `g331g` | PBE | 1.8142 | 2.1435 | 0.000 | — |
| `g331g` | HSE06 | 0.8503 | 3.7847 | 0.000 | — |
| `v331` | PBE | 3.9456 | 0.0800 | 2.000 | 15: +0.233, 14: +0.231, 32: +0.161 |
| `v331` | HSE06 | 4.2378 | 0.3515 | 2.000 | 15: +0.244, 14: +0.241, 32: +0.184 |
| `c14` | PBE | 6.9717 | 0.3554 | 0.000 | 5: +2.280, 6: −2.280, 7: −0.048 |
| `c14` | HSE06 | 5.0275 | 2.9415 | 0.000 | 5: +2.630, 6: −2.630, 7: −0.037 |
| `s221` | PBE | 1.8495 | 2.1109 | — | — |
| `s221` | HSE06 | 0.8802 | 3.7536 | — | — |

HSE06 values are after 2 SCF steps, not converged.

- **The vacancy** keeps its moment spread over the three Ti next to it, with either
  functional. A and B agree on it.
- **Co3O4** keeps the antiferromagnetic order on the two tetrahedral Co, with a total
  moment of zero.

**Co3O4's ZGEMM route** (§1's census item; first B run, all ranks): the shape route sent
7,286 of 502,460 calls to Accelerate on PBE (1.5%) and 1,508 of 74,472 on HSE06 (2.0%).
On `s221` it sent 14,353 of 828,639 (1.7%) and 3,586 of 116,062 (3.1%).

**The fold check** (§1; every B PBE run of `s221` against `Se-b12-pbe-2-B`):
- **The original criterion fails:** TOTEN per atom differs by −4.823e-5 eV/atom, against
  the 1e-5 limit. Almost all of it is VASP's Ewald term (−4.841e-5 eV/atom).
- **The criterion without the Ewald term passes,** at +1.767e-7 eV/atom in all three runs.
  That's the residual v0.8b's precursors showed (+1.8e-7, §2.2).
- **The PBE gap agrees** across the fold: 2.1109 eV on `s221` against 2.1108 eV on `b12`.

**`s221`, the 48-atom cell.** The gain shrinks with size at fixed chemistry: 1.39× to
1.06× on PBE and 2.82× to 2.13× on HSE06, from 12 to 48 atoms. Split by VASP's own
timers (means over the three runs of each build):
- **One HSE06 SCF step:** A 6,552 s, T 3,600 s, 1.82×.
- **The forces and the rest of the run:** A 11,092 s, T 4,144 s, 2.68×.
- **As on the smaller cells (§2.4),** the gain is larger in the force step than in the
  SCF steps, and fixed work weights the force step heavily.

**Host.** 50 of the 72 runs have a process other than VASP at 30% of a core or more in
a boundary snapshot, and are flagged in `v0.8e-runs.tsv`. None is dropped.

| System | PBE, flagged | HSE06, flagged |
| --- | --- | --- |
| `b12` | 5 of 6 | 3 of 6 |
| `g331s` | 5 of 6 | 6 of 6 |
| `g331g` | 6 of 6 | 6 of 6 |
| `v331` | 6 of 6 | 6 of 6 |
| `c14` | 2 of 6 | 2 of 6 |
| `s221` | 0 of 6 | 3 of 6 |

- **Most flags are Spotlight's indexer** (`mds_stores`) at about one core in the opening
  snapshot, which is taken after the previous run's copy to the external disk. It is
  absent from most closing snapshots.
- **A second Spotlight process** (`spotlightknowledged`) held about one core from 03:33
  to about 05:40 UTC, with a break around 04:25: from the end of `g331s` HSE06 run 4 to
  `g331g` HSE06 run 4.
- **Visible in the times in two places only:** `g331g` PBE run 4 (A, 432.5 s against
  427.3 and 428.3 s), which started with three processes at 76–96% of a core each,
  and `c14` HSE06's A runs, which rose by 0.9% over the set while B stayed within 0.3%.
  Every other set's repeats agree within 1%.
- **`s221`'s three flags** are macOS services: an XProtect scan
  (`XProtectRemediatorPirrit`, 80–82% of a core) at the end of HSE06 run 2 and the start
  of run 3, and the disk-cleanup service (`deleted_helper`, 37%) at the end of run 5.
  Run 3 is 0.2% faster than run 2, and run 5 within 0.1% of run 1.
- **`b12` PBE is a disturbed set.** Its six runs were the first of the chain, about 3 min
  in all, while the host was still settling (load average 5 rising to 10; `WindowServer`,
  `fileproviderd`, `mdsync` and `peopled` at 35–80% of a core in the snapshots). Both
  conditions ran slow against their quiet-host times: A 28.4 s against 25.7–26.0 s
  (§2.1), and T 20.0 s against 18.53 ± 0.07 s (§2.4, D4). It is reported as measured.
- **`b12` PBE was run again twice on 22 Nov 2026,** under the rule recorded in §1 before
  each rerun. The second rerun's set replaces the series' set as the `b12` PBE result.
  - **The first rerun** (`Sr-b12-pbe-*`, 17:22–17:25 UTC) failed the host condition. 9
    of its 12 snapshots show iCloud sync at 80–156% of a core, with Mail and Spotlight,
    after the agent's git pull of 867 files a minute before. Its B mean, 18.64 s, passed.
  - **The second rerun** (`Sr2-b12-pbe-*`, 17:30–17:33 UTC) passed both conditions. It
    started after three quiet samples 10 s apart, and none of its 12 snapshots shows a
    process outside VASP at 30% of a core or more. B's mean, 18.53 s, equals T's
    quiet-host time (D4), and A's, 25.82 s, is inside its quiet-host range (§2.1).
  - **Every pair of both reruns is `CPU A/B consistent`,** with |ΔTOTEN|/N, forces and
    stress all 0, and the same TOTEN as the series' runs (−107.30667679 eV).
  - **The disturbance moved the speedup little:** 1.42× disturbed against 1.39× in
    both reruns. 1.39× is v0.8a's figure for `b12` PBE.

**How the chain ran.** Block 1 was started on its own (`tools/series08.zsh`, detached),
not by the driver, so that block 2 waited for the user's word. That came on 21 Nov 2026,
during block 1. A hand-over driver (`tools/handover-auto08e.zsh`) then waited for block
1's chain to exit and applied the driver's two conditions: the chain ended normally, and
no B run failed a declaration check. Both held, and it started block 2 at 11:07:15 UTC,
5 s after block 1 ended. Its dry runs behaved as intended on four outcomes: block 1
unfinished, ended cleanly, a failed declaration check, and an existing block 2 log.
Block 2 ended normally at 17:17:36 UTC on 22 Nov 2026, and the driver exited with it.
Nothing was queued after it.

### 2.6 v0.8f (22–23 Nov 2026)

One detached chain of 55 runs (`tools/chain08f.zsh`), from 22 Nov 18:37:33 to 23 Nov
06:17:43 UTC (11.7 h; §1 put the stage at 10.3–14.8 h), then six untimed profiles until
06:38:58 UTC. The order was §1's: Part 3's probes, Part 2, Part 3, Part 4, then Part 1, so no
GPU run came before a CPU timing. Every run completed. A is the v0.5 OpenBLAS start and T
the final configuration. Times are `LOOP+` in seconds, mean ± SD over the three runs of a
build where there are three. Data: `docs/data/v0.8f-runs.tsv`, `v0.8f-pairs.tsv`,
`v0.8f-summary.tsv` and `v0.8f-profiles.tsv`; output files in `docs/data/outputs/v0.8f`.

#### Part 1: the GPU on the 48- and 108-atom cells

Build G, `vasp_std` PBE single point, NCORE 1. O has the GPU off, F sends every ZGEMM call
to it, and R only the calls inside v0.4's region. `s221` has no call inside the region
(§1, step 0), so it has no R runs. The time over O is per block: runs 1 and 2, 4 and 3, 5
and 6 on `s221`; runs 1–3, 4–6 and 7–9 on `g331s`.

| Step | System | O (s) | F (s) | R (s) | F over O | R over O |
| --- | --- | --- | --- | --- | --- | --- |
| U1 | `s221` (48 atoms) | 310.1 ± 0.5 | 440.6 ± 0.4 | — | **1.42×** (1.420, 1.418, 1.424) | — |
| U2 | `g331s` (108 atoms, Γ) | 955.4 ± 3.9 | 1,198.3 ± 1.3 | 1,020.9 ± 1.1 | **1.25×** (1.250, 1.254, 1.259) | **1.07×** (1.063, 1.071, 1.072) |

- **No block passes.** F and R are slower than O in every block, so "no gain from the GPU"
  extends to 48 and 108 atoms, as §1 fixed.
- **R cost time where it could have saved at most 3.8%.** Its 53,560 GPU calls are the
  ones step 0 found inside the region, worth about 3.8% of a rank's time if the GPU took
  none of it. R ran 6.9% slower than O instead.
- **The evidence is as §1 requires.** O submitted nothing to the GPU. F submitted and
  consumed every call (828,639 on `s221`, 469,368 on `g331s`), and R exactly 53,560 in each
  of its three runs.
- **Both shadow checks passed** with no failure: C1 checked all 828,639 calls of `s221`
  (worst err/tol 0.058), and C2 all 469,368 of `g331s` (0.062). They're untimed (953.4 and
  2,604.5 s).
- **All nine pairs are `VASP-verified`** (three O/F on `s221`; three O/F and three O/R on
  `g331s`). TOTEN and the forces are equal, the stress is within 2e-5 kB, and the gaps
  and band edges are equal at the resolution read (1e-4 eV).

#### Part 2: the layout at NCORE 4

8 ranks, NCORE 4, KPAR 1, A against T. L2 and L3 are one run of each build. NCORE 1's
figures are v0.8e's (§2.5), with `b12` PBE from its second rerun.

| Step | Case | A (s) | T (s) | Speedup at NCORE 4 | At NCORE 1 | Change |
| --- | --- | --- | --- | --- | --- | --- |
| L1 | `b12` PBE | 26.05 ± 0.13 | 17.57 ± 0.06 | **1.48×** (1.479, 1.481, 1.487) | 1.39× | +6.4% |
| L2 | `b12` HSE06 | 6,658.2 | 2,995.6 | **2.22×** | 2.82× | −21.2% |
| L3 | `g331g` HSE06 | 917.9 | 807.6 | **1.14×** | 1.23× | −7.4% |

Each build's time at NCORE 4 over its time at NCORE 1:

| Case | A | T |
| --- | --- | --- |
| `b12` PBE | 1.009 | 0.948 |
| `b12` HSE06 | 1.269 | 1.611 |
| `g331g` HSE06 | 1.237 | 1.336 |

- **The wording rule (§1):** L2 is outside 10% of NCORE 1's figure, so the manuscript gives
  both figures and names the layout as a limitation.
- **On HSE06, both builds are slower at NCORE 4,** T more than A. On `b12` PBE, T is 5%
  faster at NCORE 4 and A about the same.
- **What T's libraries serve at NCORE 4** (recorded, not required, as §1 fixes; sums over
  the 8 ranks unless named):
  - **`vasp_gam` makes no 3D FFT plans at NCORE 4.** On `g331g` HSE06, the plan cache's
    real-to-complex hits in rank 0 are 0 (285,592 at NCORE 1), and the selected library
    serves no request (2,262,088 at NCORE 1). v0.8b's and v0.8c's FFT changes have
    nothing to act on there.
  - **The tiny-DGEMV fast path serves at both settings:** 409,546,368 calls on `g331g`
    HSE06 at both, and 2,428,355,584 on `b12` HSE06 (2,426,941,440 at NCORE 1). On `b12`
    PBE it serves 10,936,320 calls at NCORE 4, where it served none at NCORE 1.
  - **`b12`'s grids aren't in the selection,** so it serves no request at either setting.
- **The chain's log shows a failed check for `Fl-g331g-hse-2-B`.** The chain also applied
  v0.8e's rule that every `vasp_gam` T run must show real-to-complex cache hits, a rule
  written for NCORE 1. The run found none, as above, and the chain stopped step L3, which
  had no runs left. The run completed and declared T's configuration. Under §1's rule for
  this part the count is recorded, not required, so the pair is reported like the others.
- **All five pairs are `CPU A/B consistent`.** The largest |ΔTOTEN|/N is 8.3e-10 eV/atom
  (`b12` HSE06), and the gaps, band edges and moments agree within 1 meV and 0.001 μB.

#### Part 3: r2SCAN

NCORE 1, A against T. Each case is the system's PBE single point with `METAGGA = R2SCAN`
in place of `GGA = PE`.

**The probes** (`Pm-<sys>`, one untimed T run each) set the serving rule and the budget.

| System | Probe (s) | SCF steps | Selected library's requests | Rule for its B runs |
| --- | --- | --- | --- | --- |
| `b12` | 46.6 | 15 | 0 | none |
| `c14` | 78.5 | 23 | 901,802 | some |
| `g331g` | 666.9 | 20 | 777,056 | some |
| `s221` | 489.8 | 16 | 0 | none |

- **The budget rule dropped M4 (`s221`).** The probes took 0.36 h. The sixes projected at
  0.09 h (`b12`), 0.15 h (`c14`), 1.14 h (`g331g`) and 0.84 h (`s221`), so the stage came
  to 12.2 h, above the rule's 12 h.

| Step | System | A (s) | T (s) | Speedup | Per pair | PBE | HSE06 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| M1 | `b12` | 80.96 ± 0.44 | 46.70 ± 0.05 | **1.73×** | 1.743, 1.731, 1.727 | 1.39× | 2.82× |
| M2 | `c14` | 110.11 ± 0.97 | 78.48 ± 0.01 | **1.40×** | 1.396, 1.396, 1.417 | 1.27× | 2.11× |
| M3 | `g331g` | 740.7 ± 2.7 | 667.2 ± 0.4 | **1.11×** | 1.107, 1.114, 1.109 | 1.06× | 1.23× |
| M4 | `s221` | not run (the budget rule) | | | | 1.06× | 2.13× |

The PBE and HSE06 columns are v0.8e's speedups (§2.5).

- **On every system, r2SCAN's gain lies between PBE's and HSE06's.**
- **The serving rules held.** Every T run of `c14` and `g331g` served the probe's count
  (901,802 and 777,056 requests), with 0 fallbacks, and `b12`'s served none. `g331g`'s T
  runs show 97,146 real-to-complex cache hits in rank 0. The fast path served no call on
  any r2SCAN run.
- **T's unprofiled runs match the probes** within 0.2%: 46.70 against 46.64 s, 78.48
  against 78.51 s, and 667.2 against 666.9 s.
- **All nine pairs are `CPU A/B consistent`,** with TOTEN equal, and the gaps, band edges
  and moments agree within 1 meV and 0.001 μB.

#### The profiles: r2SCAN against PBE (untimed)

T's runs with the profiler on (§1, the addition of 22 Nov 2026). Rank 0's time by library
call: FFT is the planning and execution time of the FFT library behind the `libfftw3`
shim, ZGEMM the interposer's CPU ZGEMM time, DGEMV and DGEMM the profile's BLAS totals, and
"rest" is `LOOP+` minus those four: VASP's own code and everything else. The speedup is
the same case's A over T, unprofiled (v0.8e and Part 3).

| Run | `LOOP+` (s) | FFT (s) | ZGEMM (s) | DGEMV (s) | DGEMM (s) | Rest (s) | Speedup |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `b12` PBE (`N-b12-pbe-Tf`) | 18.5 | 4.6 (25%) | 2.2 | 3.2 | 0 | 8.5 | 1.39× |
| `b12` r2SCAN (`N-b12-r2scan-Tf`) | 46.6 | 22.6 (**48%**) | 2.2 | 3.3 | 0 | 18.6 | 1.73× |
| `c14` PBE (`N-c14-pbe-Tf`) | 22.2 | 8.1 (36%) | 1.8 | 2.8 | 0 | 9.5 | 1.27× |
| `c14` r2SCAN (`N-c14-r2scan-Tf`) | 78.4 | 46.3 (**59%**) | 2.1 | 3.5 | 0 | 26.5 | 1.40× |
| `g331g` PBE (`N-g331g-pbe-T`) | 405.2 | 30.7 (8%) | 0 | 252.1 | 27.6 | 94.7 | 1.06× |
| `g331g` r2SCAN (`N-g331g-r2scan-T`) | 667.8 | 154.9 (**23%**) | 0 | 258.5 | 27.5 | 226.9 | 1.11× |
| `g331g` HSE06 fixed work (`N-g331g-hse-T`, v0.8e) | 628.6 | 204.2 (32%) | 0 | 44.4 | 34.6 | 345.5 | 1.23× |

- **The profiler costs little:** the six new runs are within 0.4% of T's unprofiled
  means. v0.8e's HSE06 profile is 4.0% above its unprofiled mean (604.5 s).
- **r2SCAN raises the FFT share on every system** (25% to 48% on `b12`, 36% to 59% on
  `c14`, 8% to 23% on `g331g`), and the speedup rises with it.
- **The BLAS time changes little:** ZGEMM, DGEMV and DGEMM stay within 0.7 s of PBE's on
  `b12` and `c14`, and within 6.4 s on `g331g`, while the FFT time grows 4.9×, 5.7× and
  5.1×. `vasp_gam` makes no ZGEMM calls.
- **VASP's own code grows too:** "rest" is 2.2× PBE's on `b12`, 2.8× on `c14` and 2.4× on
  `g331g`. T doesn't change that code, so r2SCAN's gain stays below HSE06's.
- **What the profiles don't show:** A wasn't profiled. They show where T spends its time,
  not how the speedup divides between the libraries.

#### Part 4: the attribution ladder

`c14` HSE06 fixed work, NCORE 1, restarted from `W-c14`, one run per rung in one session.
The step is the rung before over this rung.

| Rung | Manifest | Adds | `LOOP+` (s) | Step | Rung 1 over this rung |
| --- | --- | --- | --- | --- | --- |
| 1 | `v06a-off` | A, the v0.5 OpenBLAS start | 2,398.7 | — | 1.00× |
| 2 | `v06a-accel-cache` | v0.6: Accelerate BLAS and the FFTW plan cache | 1,367.0 | **1.755×** | 1.75× |
| 3 | `v07r` | v0.7: the ArmPL FFT and the ZGEMM shape route | 1,162.9 | **1.176×** | 2.06× |
| 4 | `v08s3` | v0.8a: the DGEMV stride route | 1,162.8 | 1.000× | 2.06× |
| 5 | `v08c1` | v0.8c: the FFT library chosen per kind and grid | 1,161.2 | 1.001× | 2.07× |
| 6 | `v08d1` | v0.8d: the tiny-DGEMV fast path (T) | 1,131.4 | **1.026×** | 2.12× |

- **The session check passes:** rung 1 is 0.3% above v0.8e's A mean (2,390.7 s), and rung
  6 0.1% below its T mean (1,132.6 s).
- **On `c14`, v0.6's changes give most of T's 2.12×,** with v0.7's next. v0.8d's fast path
  adds 1.026×, as its gate measured on this case (1.028×, §2.4).
- **v0.8a's and v0.8c's steps are under 1%,** which one run per rung doesn't resolve.
  The stride route answered the large-cell DGEMV regressions (§2.1), and the selection
  serves only 35,698 requests on `c14` HSE06 (§2.5).
- **One system only.** The shares belong to `c14`, a small `vasp_std` cell. v0.8b's change
  acts on `vasp_gam` only and has no rung.
- **Every rung against rung 1 is `CPU A/B consistent`,** with TOTEN equal, and the gaps,
  band edges and moments agree.

#### Host

37 of the 62 runs have a process other than VASP at 30% of a core or more in a boundary
snapshot, and are flagged in `v0.8f-runs.tsv`. None is dropped.

- **Most flags are Spotlight's indexer** (`mds_stores`) at about one core in the opening
  snapshot, as in v0.8e.
- **Other Spotlight processes** showed in two stretches: `spotlightknowledged` at 72–99%
  of a core around U2's runs 1 to 7 and C2, and `corespotlightd` at 112–131% around
  r2SCAN's `b12` and `c14` runs and two profiles.
- **The repeats agree within 1%** in every set: the largest SD is 0.9% of its mean
  (`c14` r2SCAN, A). U2's first O run is its slowest (959.7 s against 954.5 and 952.1 s).

#### How the chain ran

- **The parts' times:** the probes 22 min, Part 2 3.2 h, Part 3 1.5 h, Part 4 2.3 h,
  Part 1 4.3 h.
- **Every one of its 55 runs completed** and passed its checks, apart from the check in
  Part 2 that §1 didn't require. The chain ran detached, in its own process session.
- **The hand-over** (`tools/handover08f.zsh`, detached) waited for the chain to exit and
  started the profiles 5 s later. That was before its 08:30 UTC cut-off, so all six ran.
  It ended at 06:38:58 UTC, and nothing was queued after it.

### 2.7 v0.8g (from 23 Nov 2026)

`N-s331` ran first, on its own (23 Nov 14:27–15:32 UTC). Then one detached chain
(`tools/chain08g.zsh`, log `series-G.log`) from 23 Nov 17:08:48 UTC. A is the v0.5
OpenBLAS start and B the final configuration T (§2.4). Times are whole-job seconds, launch
to exit, mean ± SD over a build's three runs. Data: `docs/data/v0.8g-converged.tsv` (the
runs to EDIFF), `v0.8g-fixed-work.tsv` (`s331`'s HSE06 pair), `v0.8g-energy.tsv` and
`v0.8g-pbe-profile.tsv`; output files in `docs/data/outputs/v0.8g`. **Written 27 and 28 Nov
2026:** this section has every v0.8g run: `N-s331`, the chain (`C-v331`, `C-b12k884` and
`S-s331`) and the after-chain runs (`s331`'s PBE positions 3–6, the `v331` profiling pair
and the idle baseline), which ended on 29 Nov at 01:57:43 UTC.

#### The converged headliners

| System | A (s) | B (s) | Speedup | Per pair | SCF steps |
| --- | --- | --- | --- | --- | --- |
| `v331` (107 atoms, O vacancy, Γ, `vasp_gam`) | 4,114.5 ± 6.6 | 3,355.8 ± 4.4 | **1.23×** | 1.227, 1.227, 1.224 | 16 |
| `b12` (12 atoms, 8×8×4, `vasp_std`) | 52,426.3 ± 466.3 | 20,283.5 ± 67.8 | **2.58×** | 2.563, 2.571, 2.621 | 12 |

Time per SCF step, and after the steps (the forces):

| System | Step, A (s) | Step, B (s) | Step speedup | Forces, A (s) | Forces, B (s) | Forces speedup |
| --- | --- | --- | --- | --- | --- | --- |
| `v331` | 241.3 | 196.8 | 1.23× | 248.5 | 202.1 | 1.23× |
| `b12` | 3,833.5 | 1,535.6 | 2.50× | 6,421.2 | 1,853.3 | 3.47× |

- **Every run reached EDIFF, and A and B took the same number of steps,** so the time to
  solution compares like for like. §1 projected 1.22× (`v331`, at 20 steps) and about
  2.5× (`b12`).
- **The session check:** `b12`'s A runs against T1's 52,056 s (`LOOP+`, v0.6) are +0.13%
  (1-A), +0.25% (4-A) and +1.74% (5-A, below).
- **The serving rules held.** Every B run of `v331` served 13,547,502 requests from the
  selected library, with no fallback, and `b12`'s served none. The fast path served every
  B run: 1,588,566,084 calls on `v331` and 20,096,778,240 on `b12`.
- **All six pairs are `CPU A/B consistent`.** TOTEN is equal on `v331` and within 5e-9
  eV/atom on `b12`, the forces are equal, and the gaps, band edges and moments agree
  within 1 meV and 0.001 μB. `v331`: gap 0.355 eV, total moment 2.000 μB, the largest Ti
  moments +0.246, +0.243 and +0.176 μB. `b12`: gap 3.553 eV.

#### Why the forces gain more than the steps

**Added 28 Nov 2026.** On `vasp_std`, B's gain after the SCF steps (the forces and the rest
of the run: `LOOP+` minus the steps) is larger than its gain per step, as §2.4 and §2.5
noted. On `vasp_gam` the two are the same. v0.8e's HSE06 fixed work, from its output files
(`docs/data/outputs/v0.8e`, means over the three runs of each build):

| System | Binary | Step speedup | After the steps |
| --- | --- | --- | --- |
| `b12` (6×6×4) | `vasp_std` | 2.45× | 3.44× |
| `c14` | `vasp_std` | 1.89× | 2.44× |
| `s221` | `vasp_std` | 1.82× | 2.68× |
| `g331s` | `vasp_std` | 1.60× | 2.35× |
| `g331g` | `vasp_gam` | 1.22× | 1.23× |
| `v331` | `vasp_gam` | 1.22× | 1.23× |

The converged runs above show the same: 2.50× and 3.47× on `b12`, 1.23× and 1.23× on
`v331`. So does `s331`'s HSE06 pair (below): 1.71× per step and 2.55× after. Two
measurements explain it.

- **The two phases are different work.** v0.5's `sample` windows on `b12` at 8×8×4, HSE06
  fixed work on A's libraries (`docs/RESULTS-v0.5.md` §3):

  | Share of the samples | SCF step | Exact-exchange forces |
  | --- | --- | --- |
  | DGEMV | 30.4% | 59.2% |
  | DGEMM | 7.7% | 8.4% |
  | FFT | 41.8% | 19.2% |
  | VASP's own code | 15.8% | 10.8% |

  The DGEMV is mostly small calls (324×25 and 324×9) from the PAW kernels of exact
  exchange (`dllmm_kernel`, `rholm_kernel`): the calls v0.5's Accelerate route and v0.8d's
  fast path speed up. The force step has twice the steps' DGEMV share and half their FFT
  share.
- **The attribution ladder, split by phase.** §2.6's ladder (`c14`, HSE06 fixed work, one
  run per rung), with each rung's steps and the time after them from its output file
  (`docs/data/outputs/v0.8f/Fd-c14-hse-<rung>`):

  | Rung | Adds | Step (s) | Gain | After the steps (s) | Gain |
  | --- | --- | --- | --- | --- | --- |
  | 1 | A | 644.3 | — | 1,110.1 | — |
  | 2 | v0.6: Accelerate BLAS and the FFTW plan cache | 422.2 | **1.53×** | 522.7 | **2.12×** |
  | 3 | v0.7: the ArmPL FFT and the ZGEMM shape route | 346.0 | **1.22×** | 470.9 | 1.11× |
  | 4 | v0.8a: the DGEMV stride route | 345.7 | 1.00× | 471.3 | 1.00× |
  | 5 | v0.8c: the FFT library chosen per kind and grid | 345.1 | 1.00× | 470.9 | 1.00× |
  | 6 | v0.8d: the tiny-DGEMV fast path (T) | 338.6 | 1.02× | 454.2 | 1.04× |
  | | **A to T** | | **1.90×** | | **2.44×** |

  The rungs that change DGEMV and DGEMM (v0.6, which also adds the plan cache, and v0.8d)
  gain more after the steps, and v0.7's (the ArmPL FFT and the ZGEMM route) more in the
  steps. With one run per rung, a gain under 1% isn't resolved.
- **On `vasp_gam`, most of the time is outside the libraries:** 346.1 s of T's 628.6 s on
  `g331g` (rank 0, §2.5's census) is outside the profiled BLAS and FFT calls, so neither
  phase gains much.
- **Not checked:** why the force step issues relatively more of the PAW-kernel work. VASP's
  source wasn't read for it.
- **What it means for the headline:** a run's speedup depends on how much of it is forces.
  Fixed work (2 steps and the forces) weights them heavily, so `b12`'s 2.82× on fixed work
  (§2.5) is above its converged 2.58×, where the forces are 12% of A's run.

#### `b12`'s run 5-A

5-A took 52,963.7 s, 1.5% over 1-A and 4-A (52,128.7 and 52,186.4 s), so its pair has the
highest ratio. It ran under `powermetrics` (§1, the addition of 24 Nov). As the host rules
fix, it is flagged and kept, and nothing is rerun. Its extra 806 s, against 1-A's and
4-A's mean step (3,812.1 s) and forces (6,409.3 s), splits in two:

- **Steps 1–3, +288 s (3,906.1, 3,935.4 and 3,883.0 s): the Mac was busier.**
  - **At launch,** the host snapshot shows the highest load of `b12`'s six runs (9.66,
    against 7.70–8.48), with the aerial wallpaper (`WallpaperAerialsExtension`, 18.5% of
    a core) and WindowServer running, as when the display is on. 4-A's closing snapshot,
    just before, also shows the wallpaper.
  - **In the first two hours,** the whole Mac drew 63.1 and 62.6 W, against 58.6–58.8 W in
    1-A's and 4-A's. The E cores were two to three times as busy as later in the run, and
    the P cores at 812–818% against 805–806% later. CPU power rose 0.2 W, so most of the
    extra power wasn't the CPU.
- **Steps 4–12, +482 s (1.4% per step), and the forces, +36 s: no cause shows.** The
  whole Mac drew 58.8–59.1 W, within 1-A's and 4-A's 58.4–60.2 W over the same steps. The
  P cores ran at 4,056 MHz, thermal
  pressure stayed Nominal, the battery was at 80% and not charging, and P-core activity
  matched 6-B's.
- **6-B, under the same `powermetrics`, was not slower:** 20,209.1 s, 0.5% under 2-B and
  3-B (1,529.3 s per step against 1,540.4 and 1,537.1 s; forces 1,855.0 s against 1,853.5
  and 1,851.3 s). So `powermetrics` doesn't slow A and B alike, if it slows either.
- **On `v331` it slowed neither build:** the after-chain profiling pair, under
  `powermetrics`, has each build's fastest run (below, "`P-v331`"). So it is unlikely to
  explain 5-A. That pair is a 1-hour `vasp_gam` run and 5-A a 14.7-hour `vasp_std` one, so
  an effect that only appears in long runs isn't ruled out.

#### Energy to solution

The whole Mac, from the battery controller (§1, the addition of 23 Nov). Mean ± SD over
the runs the logger covered.

| System | Runs with power | A (W) | B (W) | A (kJ) | B (kJ) | Energy ratio | Above idle | Time ratio |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `v331` | A 4, 5; B 3, 6 | 67.47 ± 0.18 | 69.17 ± 0.06 | 277.4 ± 0.6 | 231.9 ± 0.1 | **1.20×** | 1.19× | 1.23× |
| `b12` | all six | 58.02 ± 0.34 | 77.12 ± 0.62 | 3,042.0 ± 43.7 | 1,564.3 ± 8.1 | **1.94×** | 1.92× | 2.58× |
| `s331` PBE | all six | 68.78 ± 0.23 | 68.52 ± 0.38 | 278.4 ± 1.3 | 270.4 ± 0.5 | 1.03× | 1.03× | 1.03× |
| `s331` HSE06 | 1-A, 2-B | 54.57 | 69.73 | 6,891.3 | 4,391.0 | **1.57×** | 1.55× | 2.01× |

"Above idle" is the ratio of the energies above the idle baseline, 3.12 W (below), which
are `energy_above_idle_kJ` in the data.

- **B takes less energy on every system.**
- **On `b12` and `s331`'s HSE06, B draws 33% and 28% more power,** so its energy gains
  (1.94× and 1.57×) are smaller than its time gains (2.58× and 2.01×). On `v331` and
  `s331`'s PBE the two builds draw within 2.5% of each other, and the two gains are close.
- **Where B's extra power goes (`powermetrics`, SCF steps):**
  - **`b12` (5-A and 6-B):** the CPU clusters drew 37.2 W on A and 43.0 W on B, about 6 W
    of the 19 W between their whole-Mac power. The P cores ran at 4,056 MHz on A and
    4,021 MHz on B.
  - **`v331` (the profiling pair):** 40.3 W on A and 38.2 W on B, with the P cores at
    4,056 MHz on both, while the whole Mac drew 1.8 W more on B (66.54 and 68.33 W over
    the runs).
  - **On both, most of B's extra power is outside what `powermetrics` reports as CPU
    power.**
- **The logger costs no measurable time.** `v331`'s A runs with it took 4,112.1 and
  4,109.5 s, against 4,122.0 s without it (1-A).
- **The charger fell back from 28 V to 20 V 18 times over the chain:** for 39, 14 and 41
  min on 24 Nov, 78 min on 25 Nov, and 23, 48 and 82 min on 28 Nov (in
  `Se-s331-hse-2-B`'s forces), and 11 times for about a minute (25–27 Nov). At 20 V it
  offered 54–88 W, at times less than the run drew, and for 2 min on 24 Nov (17:38–17:40
  UTC, during `Cv-b12k884-2-B`) it supplied nothing. The battery made up the difference,
  up to 76 W, and the battery term in the mean power accounts for it. Where a run can be
  checked against its repeats, its time doesn't show it: `b12`'s 2-B (56 min at 20 V) and
  3-B (none) took 20,341.9 and 20,299.6 s.
- **Unplugged:** the user unplugged the Mac for 8 min on 27 Nov (17:44–17:52 UTC, in
  `Se-s331-hse-1-A`'s forces). While the adapter is disconnected its accumulator stops
  counting, so its mean covers only the plugged time. `tools/energy08g.py` scales it to the
  whole run (`unplugged_s` in the data), which changes 1-A's energy by 0.4% and no other
  run's.
- **Energy above idle** lowers B's gain where B's run is much shorter, as it carries less
  idle energy: from 1.94× to 1.92× on `b12` and from 1.57× to 1.55× on `s331`'s HSE06. On
  `v331` and `s331`'s PBE it changes the ratio by 0.2% or less.

#### `S-s331`'s PBE single point

Positions 1 and 2 ran in the chain (26 Nov), and positions 3–6 after it (`tools/pair08g.zsh`,
28 Nov 18:46–23:13 UTC, §1), with the same case, manifests, timeout and checks.

| A (s) | B (s) | Speedup | Per pair | SCF steps |
| --- | --- | --- | --- | --- |
| 4,046.9 ± 19.3 | 3,946.4 ± 24.6 | **1.025×** | 1.037, 1.019, 1.020 | 18 |

The runs: A 4,065.4, 4,027.0 and 4,048.3 s; B 3,919.3, 3,952.8 and 3,967.2 s.

- **All six reached EDIFF in 18 steps, and the three pairs are `CPU A/B consistent`,**
  with TOTEN equal (−965.77043242 eV), the forces equal, and the gap (2.111 eV) and band
  edges equal.
- **1.028× per SCF step** (208.0 s against 202.4 s) and 1.005× after the steps (274.0
  against 272.6 s). Most of B's time is in the libraries A uses ("Why PBE gains little on
  the larger cells", below).
- **Energy:** 278.4 ± 1.3 kJ against 270.4 ± 0.5 kJ, 1.03× less, with the two builds'
  power within 0.4% (68.78 and 68.52 W).
- **The serving rules held:** no B run served a request from the selected library (the
  selection lists none of `s331`'s grids) or a fast-path call, as on every PBE run.
- **The first pair has the highest ratio** (1.037×, against 1.019× and 1.020×). With a
  gain this small, run-to-run differences show directly in the ratio: the A runs spread
  0.9% and the B runs 1.2%.
- **The host, flagged and kept:** 3-B's opening snapshot shows Photos' `mediaanalysisd`
  at 110% of a core (it also closed `Se-s331-hse-2-B`) and Contacts'
  `AddressBookSourceSync` at 100%. 3-B isn't the slowest B run. 6-B ran 41 min at 20 V.
  The other after-chain snapshots show nothing at 30% of a core or more.

#### `S-s331`'s HSE06 pair

HSE06 fixed work (2 SCF steps and then the forces), restarted from `W-s331`, one run of
each build.

| Run | Whole job (s) | Per SCF step (s) | After the steps (s) | Power (W) | Energy (kJ) |
| --- | --- | --- | --- | --- | --- |
| `Se-s331-hse-1-A` | 126,282.3 | 34,501.0 | 57,250.2 | 54.57 | 6,891.3 |
| `Se-s331-hse-2-B` | 62,974.4 | 20,229.8 | 22,483.7 | 69.73 | 4,391.0 |
| **B over A** | **2.01×** | 1.71× | 2.55× | | **1.57×** |

- **2.01× (n = 1 each).** §1 projected 34–44 h for A and 16–21 h for B; they took 35.1 and
  17.5 h. With v0.8e's fixed work, the gain on HSE06 at fixed chemistry is 2.82× at 12
  atoms (`b12`), 2.13× at 48 (`s221`) and 2.01× at 108 (`s331`).
- **The steps repeat closely:** 34,525 and 34,477 s on A, 20,235 and 20,224 s on B.
- **The pair is `CPU A/B consistent`** (`--fixed-work`): TOTEN within 4.6e-10 eV/atom
  (−1190.37751250 and −1190.37751245 eV), the forces equal, and the gap (3.754 eV after
  the two steps) and band edges equal.
- **The serving rules held:** 2-B served no request from the selected library, with no
  fallback, and 58,974,676,992 fast-path calls.
- **The host, flagged and kept:**
  - **1-A:** the 8 min unplugged (above), in its forces, after which the load rose to about
    21 for a few minutes. Measured afterwards, the ranks ran at 99.4–99.8% of a core.
  - **2-B:** macOS background services ran for about 3 min on 28 Nov (09:01–09:04 UTC:
    Biome and Contacts sync, storage cleanup, Spotlight). The ranks ran at 99.0% of a core
    for the first 33 s and at 100% over the next 210 s. It fell in the second SCF step,
    which took 11 s less than the first. 2-B's forces ran 2.5 h at 20 V, and its closing
    snapshot shows Photos' `mediaanalysisd` at 99.5% of a core.
  - With one run of each build, the forces can't be checked against a repeat.

#### `N-s331`: ScaLAPACK at 504 bands (untimed)

One B run of `s331`'s PBE single point (3,942.1 s), with three 60 s `sample` windows on 2
of the 8 ranks, about 10, 21 and 32 min in. ScaLAPACK's share is its outermost frames over
the main thread's samples.

| Window | Rank 1 | Rank 2 |
| --- | --- | --- |
| 1 | 0.14% | 0.14% |
| 2 | 0.13% | 0.13% |
| 3 | 0.09% | 0.10% |

- **Under §1's 1% in every window,** almost all in `pzheevx`. So there's no
  `LSCALAPACK = .FALSE.` pair, as fixed.
- **The sampler cost 0.6%:** 3,942.1 s against 2-B's 3,919.3 s.

#### Why PBE gains little on the larger cells

**Added 28 Nov 2026.** On PBE, B's gain shrinks with size: 1.39× at 12 atoms (`b12`) and
1.06× at 48 (`s221`) in v0.8e, and 1.025× on `s331` (above). `N-s331`'s samples
(above) show where B's time goes on `s331`. Each sample is charged to the library call
VASP made above it, or to VASP's own code when there is none, so the shares add up to
100% (`docs/data/v0.8g-pbe-profile.tsv`, by `tools/sample_libs.py`). The six files agree
within 1 point; pooled:

| Where B's main thread is | Share | Library |
| --- | --- | --- |
| DGEMV from `vnlac0` (the nonlocal part of the Hamiltonian) | 41.1% | OpenBLAS |
| DGEMV from `proj1` (the bands' projections) | 26.7% | OpenBLAS |
| ZGEMM | 12.0% | OpenBLAS |
| FFT | 5.5% | ArmPL |
| MPI and ScaLAPACK | 1.5% | |
| VASP's own code | 12.3% | |
| Other | 0.9% | |

- **80% of B's time is in OpenBLAS, the library A uses for the same calls.**
  - **The DGEMVs are unit-stride, on projector tables over 1 MiB** (Ti 2.7–6.1 MB on the
    48- and 108-atom cells). The stride route sends these to OpenBLAS (§2.1, #39): sent to
    Accelerate, they made `g331s` PBE 1.34–1.41× slower, as Accelerate's per-call times
    spread across the 8 processes and the slowest set the pace. The route's size threshold
    sends tables up to 1 MiB to Accelerate, which covers every table of the 12-atom cell
    (Ti 0.68 MB, O 0.30 MB) and none of the larger ones.
  - **No ZGEMM falls in the shape route's Accelerate region** (n ≥ 24, m ≥ 32, k ≥ 56),
    so they stay on OpenBLAS too.
- **So B can gain only on the remaining fifth,** mostly the FFT, which fits the 1.025×.
- **It explains the trend with size:** only on the 12-atom cell do the projector DGEMVs go
  to Accelerate. HSE06 on the same 108-atom cell gains 2.01× (above), because its time is
  in the exchange kernels' DGEMVs, which have stride 2, where OpenBLAS is 10–14× slower
  than at stride 1 (§2.1), and which go to Accelerate and the fast path.
- **A limit of choosing a library per call:** where no library on this Mac is faster for
  a call, as for these DGEMVs, the route keeps the faster one, and the run gains nothing
  there.
- **Caveats:** the samples are of B only, one untimed run, 3 windows of 60 s on 2 of the 8
  ranks, 10–32 min in, so the SCF steps and not the start. A wasn't sampled on `s331`, but
  it sends all of these calls to OpenBLAS by construction.

#### `P-v331`: the profiling pair, under `powermetrics`

`v331`'s converged run again, A then B, as `C-v331`'s, with `powermetrics` on (§1; 28 Nov
23:13–29 Nov 01:17 UTC). Reported beside `C-v331`, not one of its n = 3.

| | `Pw` (with `powermetrics`) | `C-v331`'s three runs |
| --- | --- | --- |
| A | 4,108.8 s | 4,109.5–4,122.0 s (mean 4,114.5) |
| B | 3,345.8 s | 3,351.2–3,359.9 s (mean 3,355.8) |
| B over A | 1.228× | 1.226× |

- **`powermetrics` slowed neither build here:** each `Pw` run is its build's fastest
  `v331` run, 0.14% (A) and 0.30% (B) under `C-v331`'s means, in the same 16 SCF steps
  (240.9 and 196.2 s per step).
- **The pair is `CPU A/B consistent`,** with TOTEN equal to `C-v331`'s (−1178.95644348 eV).
  2-B served what `C-v331`'s B runs served: 13,547,502 requests from the selected library,
  no fallback, and 1,588,566,084 fast-path calls.
- **Energy:** 273.4 and 228.6 kJ, 1.20×, as `C-v331`'s.
- **CPU-cluster power:** in the energy section above. The pair's `powermetrics` log is
  `pm-G-P.txt` (983 samples, with the idle baseline).
- **The host:** both ran at 20 V throughout (68 and 55 min). 2-B's opening snapshot shows
  Spotlight (`mds_stores`) at 98% of a core. Flagged and kept.

#### The idle baseline

`pair08g.zsh` waited 2,400 s with no VASP running after `Pw-v331-2-B` (29 Nov 01:17:43–
01:57:43 UTC). As fixed in §1, the baseline is the whole Mac's mean power over its last
1,800 s: **3.12 W**.

- **The battery was charging in that window.** The two `Pw` runs drew more than the
  charger offered at 20 V, so the battery was at 69% when the idle period began, and it
  charged to 80% during it (76% to 80% in the window). The mean power subtracts the
  charging power, as on the runs.
- **`powermetrics` sampled through it,** so the baseline includes its cost. The CPU
  clusters drew 0.1 W, with the P cores 4.5% and the E cores 44% active (sums over cores).

#### The machine's power log

**Added 29 Nov 2026.** macOS's power log (`pmset -g log`) records sleep and wake, and each change between AC and battery. It was read on 21 Nov 2026 at about 16:30 UTC (data request 01), and saved on 29 Nov, when it reached back to 22 Nov 10:33:59 UTC. Every v0.8 run with a start and an end is checked against both in `docs/data/v0.8-power-check.tsv`, and the events are in `v0.8-power-events.tsv`.

- **No covered run overlaps a sleep.** The only sleeps recorded, on 20 Nov (17:59–18:11 UTC) and 23 Nov (09:06–09:20), fell between runs.
- **Every run was on AC, except two:** `Cv-b12k884-2-B` (twice for a few seconds on 24 Nov, 17:38–17:39 UTC, when the charger supplied nothing) and `Se-s331-hse-1-A` (8 min on 27 Nov, 17:43–17:51, unplugged by the user). Both are in §2.7's energy notes.
- **Not covered:** the 48-atom HSE06 runs `Se-s221-hse-1-A` to `-4-A` (21 Nov 11:39 to 22 Nov 07:25 UTC) ended after the first reading and before the saved log begins, and `-5-A` started before it. They repeat within 0.27% (A) and 0.17% (B, SD over mean), which a sleep would not allow, but nothing records their power source.

#### How the chain ran

- **121.6 h, from 23 Nov 17:08:48 to 28 Nov 18:46:24 UTC,** against §1's 120–145 h.
- **The blocks:** `C-v331` 6.2 h (to 23 Nov 23:22:41), `C-b12k884` 60.6 h (to 26 Nov
  11:58:30) and `S-s331` 54.8 h (2.2 h for the PBE pair, 52.6 h for the HSE06 pair). §1
  projected 5.9–15.0 h, about 60 h and 52–68 h.
- **All 16 runs completed and passed their checks.** None was retried.
- **The host snapshots:** Spotlight's indexer (`mds_stores`) at 90–180% of a core opens 12
  of the 16 runs (not `Cv-v331-1-A`, `Se-s331-pbe-2-B` or either HSE06 run), as in v0.8e
  and v0.8f, and `Cv-b12k884-6-B`'s also shows `launchd` at 34%. Of the closing
  snapshots, only `Se-s331-hse-2-B`'s shows a process at 30% of a core or more
  (`mediaanalysisd`, above).

#### How the after-chain ran

- **7.2 h, from 28 Nov 18:46:36 to 29 Nov 01:57:43 UTC** (`tools/pair08g.zsh`, log
  `series-G-P.log`), starting as the chain ended.
- **All six runs completed and passed their checks.** None was retried.
- **The host snapshots:** `Se-s331-pbe-3-B`'s opening one (`mediaanalysisd` and
  `AddressBookSourceSync`) and `Pw-v331-2-B`'s (`mds_stores`) show a process at 30% of a
  core or more. Flagged and kept.
- **The charger** was at 20 V from 28 Nov 22:31:53 UTC to the end (206 min): the last 41
  min of `Se-s331-pbe-6-B`, both `Pw` runs and the idle baseline. The battery made up the
  difference, down to 69%.
- **`powermetrics`** (`pm08g.zsh`) sampled the `Pw` pair and the idle baseline, and
  stopped with the idle baseline.

## 3. Summary

v0.8 measured v0.7's frozen configuration on a series of materials (v0.8a), fixed the
losses it showed (v0.8a to v0.8d), and then benchmarked the final configuration T against
the v0.5 OpenBLAS start A: the series as fixed work (v0.8e), the GPU route, the layout,
r2SCAN and the attribution (v0.8f), and the converged headliners (v0.8g). One host, the
MacBook Pro (M3 Max), 8 ranks, every comparison in one session and alternating order.
VASP was relinked, never changed.

### 3.1 Time to solution

Converged HSE06, whole job (launch to exit), n = 3 per build, A B B A A B (§2.7):

| System | A (s) | T (s) | Speedup | Per pair | Energy to solution | Above idle |
| --- | --- | --- | --- | --- | --- | --- |
| `b12` (12 atoms, 8×8×4, `vasp_std`) | 52,426.3 ± 466.3 | 20,283.5 ± 67.8 | **2.58×** | 2.563, 2.571, 2.621 | 1.94× | 1.92× |
| `v331` (107 atoms, O vacancy, Γ, `vasp_gam`) | 4,114.5 ± 6.6 | 3,355.8 ± 4.4 | **1.23×** | 1.227, 1.227, 1.224 | 1.20× | 1.19× |

- **The headline is a range, 1.23× to 2.58×:** the two cases bracket the fixed-work series
  (§1's choice), so it isn't the best case.
- **A and T took the same number of SCF steps** (12 and 16) to the same results.
- **`b12` replaces v0.7's projected converged figure** (about 2.4–2.5×) with a measured
  2.58×. Its A runs are within 0.13–1.74% of v0.6's T1 (52,056 s).
- **`b12`'s run 5-A** is 1.5% over the other A runs. It is flagged and kept (§2.7), and the
  profiling pair makes `powermetrics` unlikely as the cause.

### 3.2 The series, fixed work

T over A, mean over three runs per build (the range of the three pairs). PBE is a single
point, HSE06 two SCF steps and the forces (§2.5; `s331` from §2.7).

| System | Atoms | Binary | PBE | HSE06 |
| --- | --- | --- | --- | --- |
| `b12` | 12 | `vasp_std` | 1.39× (1.386–1.401) | 2.82× (2.805–2.838) |
| `c14` (Co3O4, antiferromagnetic) | 14 | `vasp_std` | 1.27× (1.254–1.274) | 2.11× (2.099–2.124) |
| `s221` | 48 | `vasp_std` | 1.06× (1.057–1.062) | 2.13× (2.127–2.140) |
| `s331` | 108 | `vasp_std` | 1.025× (1.019–1.037) | 2.01× (one pair) |
| `g331s` (Γ) | 108 | `vasp_std` | 1.02× (1.020–1.020) | 1.86× (1.855–1.863) |
| `g331g` (Γ) | 108 | `vasp_gam` | 1.06× (1.054–1.066) | 1.23× (1.224–1.232) |
| `v331` (Γ, O vacancy) | 107 | `vasp_gam` | 1.06× (1.060–1.069) | 1.22× (1.220–1.223) |

- **HSE06 gains 1.22–2.82×, PBE 1.02–1.39×.**
- **With size, at fixed chemistry, the gain falls:** on HSE06 2.82×, 2.13× and 2.01× at 12,
  48 and 108 atoms; on PBE 1.39×, 1.06× and 1.025×.
- **With the code path:** the same 108-atom cell at Γ gains 1.86× on `vasp_std` and 1.23×
  on `vasp_gam` (HSE06).
- **Beyond the series (§2.6):** r2SCAN 1.73× (`b12`), 1.40× (`c14`) and 1.11× (`g331g`); at
  NCORE 4, `b12` PBE 1.48×, and one HSE06 run each, `b12` 2.22× and `g331g` 1.14×.
- **The GPU gains nothing at 48 or 108 atoms either (§2.6):** sending every ZGEMM to it
  made `s221` 1.42× and `g331s` 1.25× slower, and only the large calls 1.07× slower.

### 3.3 Why the gains differ

- **The forces gain more than the SCF steps on `vasp_std`** (§2.7). On A's libraries the
  force step is 59% DGEMV and 19% FFT, the steps 30% and 42%, and the DGEMV and DGEMM
  changes give the forces most of their gain. So fixed work, which weights the forces
  heavily, overstates the converged gain: `b12` is 2.82× on fixed work and 2.58× converged.
- **On PBE from 48 atoms up, 80% of T's time is in OpenBLAS,** the library A uses (§2.7):
  the large projector DGEMVs and the ZGEMMs stay on it, as no faster library was found for
  them on this Mac. Only the 12-atom cell's projector tables go to Accelerate.
- **On `vasp_gam`, most of the time is outside the libraries** (346 of 629 s on `g331g`,
  §2.5), so both phases gain about 1.2×.
- **By stage, on `c14` HSE06 (§2.6):** v0.6's Accelerate BLAS and plan cache 1.75×, v0.7's
  ArmPL FFT and ZGEMM route 1.18×, and v0.8d's fast path 1.03×, 2.12× in all. v0.8a's and
  v0.8c's changes are under 1% there; they act on the larger cells and `vasp_gam`.

### 3.4 Energy to solution

- **T takes less energy on every system** (§2.7): 1.94× less on `b12`, 1.57× on `s331`'s
  HSE06, 1.20× on `v331` and 1.03× on `s331`'s PBE. Above the idle baseline (3.12 W):
  1.92×, 1.55×, 1.19× and 1.03×.
- **T draws more power where it gains most** (33% more on `b12`), so its energy gain is
  smaller than its time gain. Most of the extra power is outside what `powermetrics`
  reports as CPU power.

### 3.5 Agreement

- **Every A/T pair of v0.8e, v0.8f's CPU parts and v0.8g is `CPU A/B consistent`:** TOTEN
  within 5e-9 eV/atom, the forces equal, and the gaps, band edges and moments within §1's
  thresholds (1 meV and 0.001 μB). The GPU pairs of v0.8f are `VASP-verified`.
- **The defect is the same state on both builds:** converged `v331` has a 0.355 eV gap and
  a total moment of 2.000 μB, with the largest Ti moments +0.246, +0.243 and +0.176 μB.

### 3.6 Limits

- **One host:** the M3 Max at 8 ranks. v0.9 repeats the series on the M5 Pro Mac mini
  (#12).
- **`s331`'s HSE06 is one pair,** and `b12`'s 5-A is flagged.
- **No metal:** it moves to the preprint's second version, with `vasp_ncl` (#45).
- **Energy is the whole Mac,** from its battery controller, and the idle baseline was taken
  while the battery charged.
- **Not traced in VASP's source:** why the force step does relatively more of the
  PAW-kernel work.


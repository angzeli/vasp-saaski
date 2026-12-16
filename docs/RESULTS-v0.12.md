# v0.12 results: what v0.11 held beyond `vasp_ncl`

**Status: v0.12a's D2 and D3 are measured on the Mac mini (§2): on `g331s`, T with every DGEMV on Accelerate is 1.039× faster than T on PBE and level with it on HSE06 fixed work, and T's converged gain over `ac-armpl` on `b12` is 1.294×. D1 has not run. v0.12b's PBE0 on `b12` is measured there too (§3): A→T is 2.754× on fixed work, and its repeat on the M3 Max has not run. v0.12c's NiO prediction is done (§4): S's converged runs gave 0.967× against the 0.979× posted before them (−1.26%), so T is slower than the stock build there, and the test did not separate #81's model from the naive figure. The other stages are plans. The plans were written on 8 and 9 Dec 2026, before their runs, and first committed in `RESULTS-v0.11.md` (9455517 for D1–D3, 47c801e for the chain's other stages, a1ef77e for the referee questions). They moved here on 9 Dec 2026, when the user narrowed v0.11 to `vasp_ncl`. On 14 Dec 2026 the user added v0.12e and v0.12f, extended v0.12b and v0.12d, and moved v0.12d's g4 into v0.12e: those outlines are below, marked with that date and written before their runs.**

v0.12 takes the stages of v0.11 that don't concern `vasp_ncl`: the three runs deferred from v0.10a, a second hybrid on `vasp_std`, a second prospective test of #81's model, and the questions the manuscript leaves open. Two stages were added on 14 Dec 2026: the comparison under other run settings, and three more held-out workloads for the prospective test, each on both machines. v0.12.0 is the release behind ChemRxiv version 3 and the journal submission (#85).

| Stage | Purpose | Host | Tracking | Name before the split |
| --- | --- | --- | --- | --- |
| v0.12a | Three runs deferred from v0.10a (D1–D3; D2 and D3 are done, §2, and D1 has not run) | MacBook (D1), Mac mini (D2, D3) | #93 | v0.11c |
| v0.12b | A second hybrid on `vasp_std`: PBE0 on `b12` (e1; done on the Mac mini, §3), with its repeat on the M3 Max (not run) | Mac mini; MacBook repeat | #99 | v0.11e, its e1 |
| v0.12c | A second held-out converged HSE06 prediction (NiO; done, §4) | Mac mini | #96 | v0.11f |
| v0.12d | What a referee will ask about the gain's origin: the strided DGEMV signature, concurrency, T's parts over a direct link, VASP's fftlib, three builds in one session, and the larger cells' profiles | both (replays, profiles); Mac mini (timed VASP) | #98 | v0.11g |
| v0.12e | Run settings: rank count, KPAR, real-space projection and coarser exchange settings | both (rank count); Mac mini (the rest) | #101 | — (its KPAR part was v0.12d's g4) |
| v0.12f | Three more held-out converged HSE06 predictions, on both machines: BiVO₄, CuGaS₂ and a molecule in a box | both | #102 | — |
| v0.12g | The summary, the data export and the v0.12.0 release | — | #100 | — (v0.12e until 14 Dec 2026) |

- **The plans below are word for word those of `RESULTS-v0.11.md`,** apart from the stage names and the cross-references the move needs. The additions of 14 Dec 2026 are marked with that date.
- **The Mac mini's runs of v0.12a–c are part of one chain,** started on 9 Dec 2026 as v0.11's Part 2 (`tools/run11all.zsh`; RESULTS-v0.11 §1 has its order and rules). They are its stages 2 (D2), 4 (e1), 6 (NiO) and 7 (D3).
- **Names made before the split are kept:** the run labels, the logs, the tools (`chain11d.zsh`, `chain11f.zsh`) and the run directory (`~/vasp-runs/v0.11`). Text written by those tools says "v0.11f" for v0.12c.
- **The labels inside a stage are unchanged:** D1–D3, e1, b1–b5 and g1–g5. Since 14 Dec 2026 g4 is retired (it is v0.12e's s2 and s3), v0.12d has g6 and g7, and v0.12e's parts are s1–s5.

## 1. Plan and setup

### v0.12a: D1–D3, the three runs deferred from v0.10a (`tools/chain11d.zsh`)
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

### v0.12b: PBE0 on `b12` (#99; stage 4 of the chain)
- **The case:** `b12-k664-hse-fw` with `HFSCREEN = 0`.
- **Runs:** the series' A against T, fixed work from `W-b12`, n = 3.
- **Added 14 Dec 2026, by the user, before its runs:** the same case and design on the M3 Max (#99), A against T, n = 3.

### v0.12c: the second held-out prediction (#96; stage 6 of the chain)
- **The case:** NiO, rock salt from COD 4329325 (Malingowski et al., *Inorg. Chem.* 51, 6096 (2012), doi:10.1021/ic202715c; a = 4.1771 Å), in its antiferromagnetic AFM-II rhombohedral 4-atom cell.
  - **Starting moments:** Ni ±2 μB.
  - **Settings:** v0.8's settings and roles, with the `Ni_pv` and `O` potentials.
  - **Mesh:** Γ-centred 4×4×4 or 6×6×6, chosen by v0.10b's rule (the larger whose projected A converged run is 2–5 h).
  - **The rest is #83's, unchanged:** #81's model, and T unretuned. The 5% separation check is reported, not a stop.
- **Runs:** sizing, b1–b3, the prediction posted on #96, b5. The T converged runs need the post confirmed on #96 within 24 h.

### v0.12d: the questions the manuscript leaves open (#98; the plan's outline, 9 Dec 2026, before its runs)
Questions a referee will ask about where the gain comes from, which no earlier stage of v0.11 or v0.12 measures, and one about VASP's own FFTW plan cache, fftlib (Wende, Marsman and Steinke, CUG 2016), which no build here has used. #98 holds each part's full plan.

**Changed 14 Dec 2026, by the user, before any of these runs:** g4 moved to v0.12e, and g6 and g7 were added.

| Part | Question | Hosts | Runs | Decision rule, fixed before the runs |
| --- | --- | --- | --- | --- |
| g1 | What in the strided DGEMV signature makes OpenBLAS slow | both | Replay, no VASP. The augmentation DGEMVs (324×9 and 324×25, trans N and T), `incx` and `incy` 1 or 2 and `beta` zero or one, on OpenBLAS, Accelerate and libvmb's kernel, at 1 and 8 processes, in cache | A factor is the cause if changing it alone from `vasp_gam`'s signature gives at least 80% of the log-ratio between the two signatures on OpenBLAS |
| g2 | Why Accelerate slows when eight processes call it at once | both | Replay, no VASP. v0.9c's calibration classes at 1, 2, 4, 6 and 8 processes, warm and cold | Aggregate throughput "plateaus" or "grows", by thresholds the user fixes before the runs (#98 proposes them) |
| g3 | How T's gain over `ac-armpl` divides among its parts | Mac mini | `b12` HSE06 fixed work: rungs `ac-armpl`, libvmb with the plan cache and the tiny-DGEMV path off, the same with the cache on, and T. Each adjacent pair A B B A A B | The three steps' product must reproduce a6's 1.276× within 2% (v0.10's drift bound), or the division is reported as not closed |
| g4 | Moved to v0.12e on 14 Dec 2026: its s2 and s3 | | | |
| g5 | How SAASKI's plan cache compares with VASP's fftlib | MacBook (build), Mac mini (runs) | A bounded feasibility step (build with fftlib, changing only `makefile.include`; show plan reuse; agreement with A); then that build against its twin and against T, on `b12` and `g331g` HSE06 fixed work | Step 1 passes or stops with its reason; the fftlib build is a reference only |
| g6 | How A→T divides between the fixed libraries and interposition in one session (added 14 Dec 2026) | Mac mini | HSE06 fixed work on `b12`, `c14`, `g331s` and `g331g`: A, F (`ac-neon`) and T, nine runs per case in the order A F T, F T A, T A F | The manuscript's division is confirmed if the one-session A→F and F→T are each within 2% of the figures combined across stages (v0.10's drift bound); otherwise the one-session figures replace them |
| g7 | Why the hybrid gain falls with cell size, and why the forces of the larger cells gain less on the M5 Pro (added 14 Dec 2026) | both | Untimed. T's profiling build on `b12`, `g331s`, `s221` and `g331g`, HSE06 fixed work, with one rank sampled in the steps and in the forces; A sampled on `b12`, `g331s` and `g331g` | A cause is named only where one class of work accounts for at least 80% of the difference; otherwise the shares are reported and the cause is given as not established |

- **g3's R1/R0 is not the interposer alone.** Below the ZGEMM shape rule, and for every BLAS or LAPACK routine libvmb doesn't interpose, the libvmb rungs call OpenBLAS where `ac-armpl` calls Accelerate (§1 of RESULTS-v0.10). That step is reported with those counts.
- **No replay runs on a host while a timed chain runs there.** g1 and g2 run on the Mac mini after Part 2 (RESULTS-v0.11 §1), or on the MacBook when it is idle. g3 and g5–g7 follow Part 2 on the Mac mini.
- **g6's order** puts each build once in each round and once in each position of a round, so a linear drift cancels in every build's mean, and the three rounds give the spread.
- **g7's runs are untimed:** shares of time are reported, not times. Its sampling windows, its labels and the way a class's share of a difference is computed are recorded here before the runs.
- **The rest as everywhere:** none of it is part of #86's gate; T's defaults don't change; pairs are A B B A A B, n = 3, one VASP run at a time, nothing rerun, with every agreement check of RESULTS-v0.11 §1.
- **Machine time after Part 2:** about 2 days on the Mac mini, and about 12 h on the MacBook. The estimates and their sources are in #98.

### g6, s1 and the first line of s2 on the Mac mini: runs, labels and timeouts (14 Dec 2026, before the runs)
These three parts need no new input and no new build, so they run first, in one chain: g6, then s1, then the first line of s2. Their outlines are in the tables of v0.12d and v0.12e in this section.

- **Tool:** `tools/chain12.zsh` in the v0.12 workspace, ported from v0.11's `chain11d.zsh`. Each run's checks are unchanged: completion, the declared configuration, T's serving rules, and no backend for a fixed-library build. The rank count and KPAR are now set per run.
- **Every run** is HSE06 fixed work from the series' precursor (`W-<sys>`, v0.9's), `NCORE = 1`, on the series' inputs.
- **Builds:**

  | Letter | Build | `vasp_std` | `vasp_gam` |
  | --- | --- | --- | --- |
  | A | the stock link, libvmb declaring everything off | `v09-off` | `v09g-off` |
  | F | `ac-neon`, v0.10a's fixed build | `v10-ac-neon` | `v10g-ac-neon` |
  | R | `ac-armpl`, the fastest fixed build on `b12` | `v10-ac-armpl` | — |
  | T | SAASKI's shipped configuration | `v09-t` | `v09g-t` |

- **g6,** eight ranks, KPAR 1:
  - **Cases, in this order:** `b12`, `c14`, `g331s` (`vasp_std`), `g331g` (`vasp_gam`).
  - **Labels:** `g6-<sys>-<i>-<A|F|T>`, i = 1–9, in the order A F T, F T A, T A F. A's runs are 1, 6 and 8, F's 2, 4 and 9, and T's 3, 5 and 7.
  - **Figures:** each build's mean `LOOP+` over its three runs; A→F, F→T and A→T from those means; and the same three ratios within each round as the spread.
  - **The figures combined across stages,** for the 2% rule, are RESULTS-v0.10 §7.1's HSE06 fixed-work A→F and F→S for the same case.
- **s1,** KPAR 1:
  - **Cases:** `b12` with A, R and T, then `g331g` with A and T.
  - **Order:** the rank counts 4, 6, 8, 12 and 16, and at each rank count the builds in the order A, R, T. One run each.
  - **Labels:** `s1-<sys>-n<ranks>-<A|R|T>`.
- **s2, first line,** eight ranks:
  - **Case:** `b12` with A, R and T.
  - **Order:** KPAR 1, 2, 4 and 8, and at each KPAR the builds in the order A, R, T. One run each.
  - **Labels:** `s2-b12-k<KPAR>-<A|R|T>`.
- **Reports after each step, which stop nothing:**
  - g6: `compare_runs.py --fixed-work` for A against F, A against T and F against T in each round;
  - s1 and s2: each run's energy and step count against the same build's eight-rank or KPAR = 1 run of the same scan.
- **The crash rule** is v0.10's (RESULTS-v0.10 §1). A rerun follows its step's last run in g6, and the last run at its own rank count or KPAR in s1 and s2.
- **Timeouts (s), which only stop a hung run:**

  | Runs | Timeout | Basis |
  | --- | --- | --- |
  | g6 `b12`, `c14`, `g331s`, `g331g` | 15,800, 7,200, 5,800, 2,300 | v0.10's lines |
  | s1 `b12` at 4, 6 ranks | 27,300, 18,200 | 3 × the eight-rank A run × 8 / ranks |
  | s1 `b12` at 8, 12, 16 ranks | 15,800 | v0.10's line |
  | s1 `g331g` at 4, 6 ranks | 4,000, 2,700 | as `b12`'s |
  | s1 `g331g` at 8, 12, 16 ranks | 2,300 | v0.10's line |
  | s2 `b12` | 15,800 | v0.10's line |

- **Size:** 73 runs, 36 in g6, 25 in s1 and 12 in s2. At most about 42 h: g6 about 15 h from the builds' times in RESULTS-v0.9 §2 and RESULTS-v0.10 §5, and s1 and s2 by #101's bounds.
- **Still to record before their runs:** the second line of s2 and s3, which depend on these scans, and s4, s5, g3, g5 and g7.

### Chain 2 on the Mac mini, and its first wave: s4, s5, N2 and r2SCAN (15 Dec 2026, before the runs)
On 15 Dec 2026 the user approved a second chain on the Mac mini, to follow chain 1 and run for about ten days while nobody can reach the machine. Its parts are recorded here wave by wave, each before its runs.

- **What the user decided (15 Dec 2026):**
  - chain 2 starts when chain 1 ends, before v0.11 closes: an exception to the rule of 14 Dec that new v0.12 runs wait for v0.11's M3 Max repeats;
  - it holds the rest of v0.12e on this host (s2's second line, s3, s4, s5), v0.12d's g3 and g7, v0.12f's three predictions, and four additions: NiO's loss (N1, N2), r2SCAN on the Mac mini, three more held-out predictions (P6–P8: silicon, a MoS₂ monolayer and aluminium) and workflow types (a relaxation, molecular dynamics, a band structure and a metal slab);
  - each machine posts its own predictions on #102, as v0.12f says;
  - the thresholds proposed for s4 and s5 (5%) become fixed;
  - g5, g1 and g2 are not in chain 2.
- **Tool:** `chain12b.zsh` in chain 2's folder: `chain12.zsh`'s launcher, run checks, crash rule and verdicts, unchanged, with the steps below. One VASP run at a time; the steps run in the order below, and a step that stops does not stop the next. Every run has eight ranks, `NCORE = 1` and `KPAR = 1`. T is unchanged.
- **Builds:** as chain 1's (A, F, T; the table above).
- **The variant cases** are copies of the series' cases (v0.9's inputs) with one INCAR line changed, or for `NKRED` one line added, and their `SYSTEM` line marked. Nothing else differs.
- **T's serving checks:** on the series' own cases, as chain 1 checks them. On the variant cases the FFT selection's requests and the tiny DGEMV path's calls are recorded, not checked, because these settings change the grids and the calls.

| Step | Question | Cases and workload | Builds and order | Labels | Timeout (s) |
| --- | --- | --- | --- | --- | --- |
| s4 | v0.12e's s4: `LREAL = Auto` | `g331s`, `g331g`, `v331`: the PBE single point and HSE06 fixed work from `W-<sys>` | A against T, A T T A A T | `s4-<sys>-<pbe\|hse>-<i>-<A\|T>` | PBE 2,400, 1,100, 1,200; HSE06 5,800, 2,300, 2,300 |
| s5 | v0.12e's s5: coarser exchange | `b12` HSE06 fixed work, with `PRECFOCK = Fast`, and with `NKRED = 2` | as s4 | `s5-b12-<fast\|nkred>-<i>-<A\|T>` | 15,800 |
| N2 | Does T's loss on converged NiO (§4) repeat, and is it the libraries or interposition? | `nio-k666` converged HSE06 from `W-nio-k666` (v0.12c's case and precursor) | A, F and T in one session: A F T, F T A, T A F (g6's order) | `n2-nio-<i>-<A\|F\|T>` | 32,000 |
| r2SCAN | Does T's gain hold for r2SCAN on the M5 Pro? (Measured so far on the M3 Max only.) | the series' r2SCAN single points: `b12`, `c14`, `g331s`, `g331g` | A against T, A T T A A T | `r2-<sys>-<i>-<A\|T>` | 1,800, 1,800, 9,000, 6,000 |

- **Decision rules:**
  - **s4 and s5:** the gain holds on a case and workload if its A→T, the mean of the three pairs, is within 5% of the series' figure on this host (RESULTS-v0.9 §2: `g331s` 1.063× PBE and 1.762× HSE06; `g331g` 1.137× and 1.189×; `v331` 1.146× and 1.190×; `b12` HSE06 2.781×). Otherwise both figures are reported as a dependence on the setting.
  - **N2:** the measure is the whole job (`elapsed_s`). T's loss repeats if T is slower than A in all three rounds. If it repeats, it is put down to the fixed libraries if F is also slower than A in all three rounds, to interposition if F is slower than A in none of them, and is reported as mixed otherwise. If it does not repeat, all three rounds are reported beside v0.12c's figure. Every run must reach EDIFF; one that does not is reported, not rerun.
  - **r2SCAN:** reported, with no rule.
- **Reports after each step, which stop nothing:** `compare_runs.py` for each pair (`--fixed-work` for fixed work, whole job for the single points and N2), and for N2 A against F, A against T and F against T in each round.
- **The crash rule** is v0.10's, as in chain 1.
- **Size:** 81 runs (36, 12, 9 and 24), about 50 h: s4 at most 6.5 h and s5 at most 10.3 h (#101's bounds), N2 about 27 h (nine runs near v0.12c's 2.9–3.0 h converged runs), and r2SCAN about 6 h (a guess: two to three times the series' PBE single points).
- **Still to record before their runs:** chain 2's later waves; they follow, with g7 and N1 in the MacBook's section.
- **Added 16 Dec 2026, after s4 and s5 were refused:**
  - **What happened:** when chain 2 started, all eight s4 and s5 steps were refused at their preflight and none of their runs started. The mark on the variant cases' `SYSTEM` line was "(chain 2: <case>)", and the runner's INCAR reader refuses parentheses anywhere in an INCAR. N2 and r2SCAN, on unchanged cases, were not affected; N2 started next.
  - **The fix:** the marks were rewritten as "chain 2 <case>", without parentheses. No other input changed. Every chain 2 case is checked with the runner's own INCAR, POSCAR and KPOINTS readers before s4 runs. The third wave's four workflow cases carried the same mark and were rewritten the same way, before their runs.
  - **A second fault, fixed at the same time:** `chain12b.zsh` had no entry for `v331`, so s4's two `v331` steps would have been refused as well. s4 and s5 now run through g7's tool (`chain12h.zsh`), which has it, with their steps, labels, timeouts and rules unchanged.
  - **The order:** s4 and s5 run after r2SCAN, not first.

### Chain 2's second wave: the held-out predictions P3–P8 on the Mac mini (15 Dec 2026, before the runs)
v0.12f's three predictions on this host, and the three the user added on 15 Dec 2026. Each is a held-out test of #81's model with #83's rules, as v0.12c's NiO was.

- **The workloads:** P3–P5 are v0.12f's; P6–P8 are the user's addition of 15 Dec 2026, run on the Mac mini only, on `vasp_std`. None is a system of the series, of #83 or of #96.

| Test | Workload | Structure (unrelaxed) | Binary | Size candidates |
| --- | --- | --- | --- | --- |
| P3 | BiVO₄, monoclinic scheelite, 12-atom primitive cell | COD 9013437: Sleight, Chen, Ferretti and Cox, *Mater. Res. Bull.* 14, 1571 (1979), 295 K | `vasp_std` | Γ-centred 2×2×2, 3×3×3, 4×4×4 |
| P4 | CuGaS₂, chalcopyrite, supercells of the 16-atom cell at Γ | COD 9009886: Abrahams and Bernstein, *J. Chem. Phys.* 59, 5415 (1973), 298 K | `vasp_gam` | 64 atoms (2×2×1), 128 atoms (2×2×2) |
| P5 | guanine (C₅H₅N₅O) in a cubic box at Γ | GW100's geometry (`setten/GW100`, `73-40-5.xyz`; van Setten et al., *J. Chem. Theory Comput.* 11, 5665 (2015)), centred in the box | `vasp_gam` | 20, 25, 30 Å |
| P6 | Si, diamond, 2-atom cell | COD 9011998: Hom, Kiszenick and Post, *J. Appl. Cryst.* 8, 457 (1975), 25 °C | `vasp_std` | 8×8×8, 12×12×12, 16×16×16 |
| P7 | MoS₂ monolayer, 3 atoms, 20 Å of vacuum | one layer of 2H-MoS₂, COD 1010993: Dickinson and Pauling, *J. Am. Chem. Soc.* 45, 1466 (1923) | `vasp_std` | 6×6×1, 9×9×1, 12×12×1 |
| P8 | Al, fcc, 1-atom cell | COD 9012002: Straumanis, *J. Appl. Phys.* 20, 726 (1949), 25 °C | `vasp_std` | 8×8×8, 12×12×12, 16×16×16 |

- **Why the 1923 MoS₂ entry:** its sulphur height gives Mo–S 2.414 Å, the usual value. The modern single-crystal entry in the database (COD 9007660) gives 2.366 Å with its listed coordinate, which we could not check against the paper. The older entry's a (3.15 Å) is 0.3% short of the modern 3.161 Å. Neither choice matters for a timing comparison; the choice is recorded so the cell can be rebuilt.
- **Settings:** v0.8's, unchanged, as in #83 and v0.12c: PBE precursor, HSE06 probe, fixed work and converged runs; `ENCUT` 600, `PREC` Accurate, `LREAL` .FALSE., `EDIFF` 1e-6, Gaussian smearing 0.05 eV. Aluminium alone has Methfessel–Paxton smearing, `ISMEAR` 1 and `SIGMA` 0.2, because it is a metal. `NBANDS` is VASP's default. Potentials: VASP's recommended PAW_PBE set (Bi_d, V_sv, O, Cu, Ga_d, S, C, H, N, Si, Mo_sv, Al). Every run has eight ranks, `NCORE` 1 and `KPAR` 1. T is unchanged.
- **Size rules,** on A's projected converged run (#83's projection, 12 SCF steps):
  - P3 and P4: the largest candidate inside 2–5 h, as v0.12f says, or the closest to it if none is inside;
  - P5: the largest box at most 1 h, or the 20 Å box if none is (v0.12f's proposal, fixed by the user on 15 Dec 2026);
  - P6–P8: as P3, with the window 1–3 h (the user, 15 Dec 2026), so that three tests fit.
  - Sizing goes up the candidates and stops at the first whose projection is above the window. A larger candidate whose precursor or probe does not finish within its sizing timeout counts as above the window.
- **Steps per workload, #83's and v0.12c's:**
  - sizing and b1 (A converged), untimed; #81's 5% separation check from b1 is reported, not a stop;
  - b2, HSE06 fixed work, A S S A A S;
  - b3, A converged ×3;
  - b4, the prediction, posted on #102;
  - b5, S converged ×3 and one more A converged run (the drift run).
  - S's converged runs start only after the post is confirmed on #102, within 24 h of b4; otherwise b5 is not run.
  - Every converged run must reach `EDIFF`. If one does not (aluminium is the likeliest), that workload's test stops there and is reported as such.
- **Success, per test, as #83's:** |S_obs / S_pred − 1| ≤ 5%, and S_pred closer to S_obs than the naive figure is. Every test is reported whatever it gives.
- **Timeouts:** precursor and probe during sizing, P3 and P4 9,000 and 4,500 s, P5 2,400 and 1,200 s, P6–P8 5,400 and 2,700 s. The rest are set as v0.11f set them: b1 3× the projection; fixed work and converged runs 3× from the probe and b1, rounded up to 100 s.
- **Tools:** `chainP.zsh`, `predictP.py` and `postP.zsh` are v0.11f's `chain11f.zsh`, `predict11f.py` and `post11f.zsh`, made general over the six workloads, with their rules unchanged. `buildP.py` writes the cases. On v0.12c's NiO runs they give back v0.12c's size choice and its prediction, S_pred 0.9794×.
- **Size:** about 23 runs per workload, about 140 runs in all; machine time about 125 h (a guess: about 35 h for each of P3 and P4, 10 h for P5, 15 h for each of P6–P8).

### Chain 2's third wave: s2's second line, s3 and four workflow types (15 Dec 2026, before the runs)
- **s2's second line and s3, as v0.12e says,** on `b12` HSE06 fixed work, with A, R (`ac-armpl`) and T:
  - **The measure of "fastest", fixed here before the runs:** the least `LOOP+` of the one fixed-work run of each layout (s1 and s2 have one run per layout).
  - **s2's second line:** for each build whose fastest rank count in s1 is not eight, `KPAR` 2, 4 and 8 where they divide it, at that rank count. Labels `s2-b12-n<ranks>-k<KPAR>-<A|R|T>`. At most nine runs; timeouts as s1's at that rank count.
  - **s3:** each build at its fastest layout among s1, s2 and s2's second line, A T T A A T for T against A and R T T R R T for T against R. Labels `s3-b12-<A|R>-<i>-<A|R|T>`. The chosen layouts are logged before s3's first run. 12 runs; timeout 27,300 s.
  - **Reported, with no rule** (v0.12e). The comparison at eight ranks and `KPAR` 1 stays as it is; best against best is reported beside it.
  - **One change to the crash rule:** a run that does not complete is rerun at once, not at the end of the step, so that the rerun has its own layout.
- **Four workflow types, the user's addition of 15 Dec 2026:** does T's gain hold beyond single points and fixed work? A against T, A T T A A T, on the series' cases with the lines below changed or added. Each run does the same work: the relaxations and the MD have a fixed number of ionic steps.

| Step | Workflow | Case | Binary | Measure | Timeout (s) |
| --- | --- | --- | --- | --- | --- |
| `wf-slab` | PBE relaxation of CO on Cu(111), five ionic steps | 3×3 Cu(111), four layers (the bottom two fixed), CO upright on top of a Cu (C–Cu 1.85 Å, C–O 1.15 Å), 15 Å of vacuum; fcc Cu from COD 9012043 (Otte, *J. Appl. Phys.* 32, 1536 (1961)); v0.8's settings with `ISMEAR` 1 and `SIGMA` 0.2; Γ-centred 4×4×1; 38 atoms | `vasp_std` | whole job | 7,200 |
| `wf-md` | PBE molecular dynamics, 20 steps of 1 fs, Nosé thermostat at 300 K, a fixed random seed | `g331` PBE single point with `IBRION` 0, `NSW` 20, `POTIM` 1, `TEBEG` 300, `SMASS` 0 | `vasp_gam` | whole job | 7,200 |
| `wf-band` | HSE06 band structure | `b12`: the 6×6×4 mesh's 30 irreducible points and 17 zero-weight points on Γ–X–M–Γ–Z; a PBE precursor `W-b12band` on the same list (A, untimed), then HSE06 fixed work from it | `vasp_std` | `LOOP+` | 21,600 (the precursor 1,800) |
| `wf-relax` | HSE06 relaxation, three ionic steps | `v331` converged HSE06 with `IBRION` 2, `NSW` 3, `ISIF` 2, `EDIFFG` −0.02, from `W-v331` | `vasp_gam` | whole job | 27,000 |

- **Reported, with no rule.** Each pair is checked by `compare_runs.py`, with `--fixed-work` for the band structure. The relaxations and the MD must also end at the same energies, which `compare_runs.py` reports.
- **Size:** about 46 runs, about 45 h (s2's second line at most 7 h and s3 at most 8.4 h, #101's bounds; the workflow types about 27 h, a guess).
- **Order:** after the second wave; the workflow types cheapest first.

### Chain 2's fourth wave: g3 (15 Dec 2026, before the runs)
v0.12d's g3 (#98): how T's gain over `ac-armpl` on `b12` (a6's 1.276×) divides among its parts.

- **The ladder,** `b12` HSE06 fixed work from `W-b12`, eight ranks, `NCORE` 1, `KPAR` 1, `LOOP+`:

| Rung | Build | Manifest | Declared configuration |
| --- | --- | --- | --- |
| R0 | `ac-armpl`, no libvmb | `v10-ac-armpl` | no backend |
| R1 | libvmb at T's commit with T's defaults, except no plan cache, no FFT selection and no tiny-DGEMV path | `q2-r1b` | `accelerate false+kinds libarmpl_lp64.dylib n>=24,m>=32,k>=56 stride+small/accelerate sel:off tiny:off` |
| R2 | R1 with the plan cache and T's FFT selection | `q2-r2` | as T, with `tiny:off` |
| R3 | T | `v09-t` | T's |

- **One change from #98's plan:** #98's R1 kept T's FFT selection with the cache off. libvmb refuses that at startup, because the selection works through the plan cache. So R1 also has no selection, and the step R1→R2 adds the plan cache and the selection together. It is reported that way.
- **The builds** are made as T_d was: libvmb rebuilt at T's commit `2f0136d` with changed build defaults, `vasp_std` relinked by T's route with T's SDK, copied to the Mac mini byte for byte, and manifests written there.
- **Runs:** each adjacent pair (R0/R1, R1/R2, R2/R3) X Y Y X X Y, n = 3: 18 runs, labels `g3-r<ab>-<i>-<R<a>|R<b>>`. Timeout 15,800 s (s2's on `b12`).
- **Checks:** every pair `CPU A/B consistent` (`--fixed-work`; `--no-backend off` with R0), each libvmb rung's declared configuration, and the observables afterwards.
- **R1/R0 is not the interposer alone,** as v0.12d says: below the ZGEMM shape rule, and for every BLAS or LAPACK routine libvmb doesn't interpose, R1–R3 call OpenBLAS where R0 calls Accelerate. It is reported with the rank reports' ZGEMM counts.
- **Decision rule (#98, fixed before the runs):** closed if the product of the three steps reproduces a6's 1.276× within 2% (v0.10's drift bound); then each step is reported as T's parts on `b12`. Otherwise the three steps are reported as not closed, with how far their product is from a6.
- **Size:** about 9.6 h (#98's estimate). Queued after the third wave.

### The MacBook's chain: D1, PBE0, s1, s3, g1, g2, g7 and P3–P5 (15 Dec 2026, before the runs)
Every run the MacBook owes for v0.11 and v0.12 goes in one detached chain, started on a quiet MacBook when the user says so. v0.11's repeats on the M3 Max come first (RESULTS-v0.11 §1); v0.12's follow, in the order of the table.

**The user's decisions of 15 Dec 2026, before the runs:**
- **s1's rank counts on the MacBook** are 4, 8, 10 and 12, as v0.12e proposed. The M3 Max has 10 performance and 4 efficiency cores.
- **g2's thresholds** are #98's: a class's aggregate throughput "grows" if G(8) ≥ 5, and "plateaus" if G(8) ≤ 2.5 and G(8) ≤ 1.25 × G(4). G(N) is the aggregate calls per second at N processes over that at one.
- **g2 has no extra `powermetrics` round.**
- **P3–P5 run on the MacBook too,** as #102 planned.
- **The chain pauses after v0.11's repeats** for v0.11.0's release tests, at most 24 h.

| Order | Part | Runs | Labels | Timeouts (s) |
| --- | --- | --- | --- | --- |
| 1 | D1 (#93) | `g331g`, `v331`: PBE single point, then HSE06 fixed work; T_d T T T_d T_d T each | `D1-<sys>-<pbe\|hse>-<i>-<D\|T>` | 1,300 and 2,300 (`g331g`), 1,500 and 2,200 (`v331`) |
| 2 | PBE0's repeat (#99) | the Mac mini's case, `b12-k664-pbe0-fw`, fixed work from `W-b12`; A T T A A T | `Ne1-b12-<i>-<A\|T>` | 15,800 |
| 3 | s1 (#101) | `b12` and `g331g` HSE06 fixed work, A and T at 4, 8, 10 and 12 ranks, `KPAR` 1 | `s1-<sys>-n<ranks>-<A\|T>` | s1's lines: `b12` 27,300 at 4 ranks and 15,800 otherwise; `g331g` 4,000 and 2,300 |
| 4 | s3 (#101) | `b12` HSE06 fixed work, A T T A A T, each build at its fastest rank count in this host's s1 | `s3-b12-A-<i>-<A\|T>` | 27,300 |
| 5 | g1, g2 (#98) | replays, no VASP | — | — |
| 6 | g7 (#98) | untimed profiles (the next section) | `g7-<sys>-<Tp\|A>` | the next section's |
| 7 | P3–P5 (#102) | the Mac mini's size, its precursor and probes, then b1–b3, the post, b5 | as the Mac mini's | as the Mac mini's rules |

- **Builds:** the series' A and T of v0.8 (manifests `v06a-off` and `v08d1` on `vasp_std`, `v08g-off` and `v08d1g` on `vasp_gam`), T_d `v11g-td` (v0.12a), and T's profiling build (next section). There is no `ac-armpl` run here, so s1 and s3 compare A and T only, as v0.12e planned.
- **Inputs and restart files:** v0.8's cases, copied to the run disk and checked against v0.8's `INPUTS.sha256`, and v0.8's WAVECAR donors. PBE0's case is the Mac mini's. P3–P5's inputs are built by the Mac mini's tool from the same structures (chain 2's second wave).
- **Timeouts** are the series' lines, set from the slower host; they only stop a hung run.
- **s3 on this host:** s2 doesn't run here, so each build's fastest layout is its fastest rank count in s1 at `KPAR` 1 (the least `LOOP+`). s1's eight-rank runs are the reference, as on the Mac mini. A run that does not complete is rerun at once under the crash rule, so that the rerun has its own layout.
- **g1:**
  - **16 rows, not 32.** v0.8c's raw profile of `N-g331g-hse` shows `beta` one on every augmentation DGEMV, on every rank, so `beta` is held at one and g1 has two factors, as #98 provided.
  - **Runs:** v0.8a's driver and settings (`--reps 9 --calls 100`, warm, 1 then 8 processes), and the three series (OpenBLAS 0.3.34, Accelerate, libvmb's tiny-DGEMV kernel) in mirrored order.
  - **Before the timed steps,** an untimed check that the kernel serves every row.
  - #98's rule is unchanged.
- **g2:**
  - **The plan:** v0.9c's calibration plan as run on the MacBook (196 shapes: the Mac mini's census shapes and weights; 5 repetitions of 20 calls; cold 256 MB), copied for each process count with only the count changed.
  - **Runs:** `vmb_calibrate.py run`, unchanged, at 1, 2, 4, 6 and 8 processes in that order, warm and cold. A round that starts on a busy host is left out. Since the counts run in one order, a slow drift over the run would be confounded with the count; the order is reported.
  - **"Contradicted"** is read as Accelerate's DGEMM and unit-stride DGEMV growing in all four cells (both classes, warm and cold). Anything between "supported" and that is mixed.
- **P3–P5 on this host:**
  - **The size is the Mac mini's,** as its post on #102 gives it. Without that post, the workload doesn't run here.
  - **Before b1,** it runs that size's PBE precursor and HSE06 probes, A and S, untimed. T's serving expectations and b1's timeout come from them, as on the Mac mini.
  - **b1's check** (reported, not a stop) uses the M3 Max's `b12` speedups, 2.454 and 3.437 (#83).
  - **The post:** its own prediction goes on #102 before its T converged runs, under #102's rules. The labels are the Mac mini's (`W-`, `Gp-`, `G1-`, `Ge-`, `Gc-<size>-…`), in the MacBook's run folder.
- **The rest as everywhere:** one VASP run at a time, the launcher's gates, nothing rerun except under the crash rule, T unchanged, and every check of v0.12a–c and v0.12e. Each step's runs are preflighted just before it.
- **Machine time:** about 5 days after v0.11's repeats and the pause, mostly P3–P5, whose times are guesses (#102). g1 and g2 take about 1.5–2.5 h together: v0.8a's and v0.9's replays on this host.

### g7 and N1: the profiles, on both machines (15 Dec 2026, before the runs)
v0.12d's g7 (#98) and N1 (#115) are untimed profiles: shares of time are reported, not times.

- **Builds:** T's profiling build, `q2-tp` (`vasp_std`) and `q2g-tp` (`vasp_gam`): libvmb at T's commit `2f0136d` with T's defaults plus `PROFILE_DEFAULT=1` (as v0.11b's `v11n-tp`), relinked by T's route. It declares T's configuration. The same two executables run on both machines, with a manifest written on each. A is the series' stock build on each host.
- **Runs, one at a time,** HSE06 fixed work from the series' donors, eight ranks, `KPAR` 1:

| Part | Cases | Runs | Labels | Timeouts (s) |
| --- | --- | --- | --- | --- |
| g7 | `b12`, `g331s`, `s221` (`vasp_std`), `g331g` (`vasp_gam`) | T's profiling build on each; A on `b12`, `g331s` and `g331g` | `g7-<sys>-<Tp\|A>` | 15,800, 5,800, 34,200, 2,300 |
| N1 (Mac mini) | NiO, `nio-k666-hse-fw` from v0.12c's `W-nio-k666` | T's profiling build, then A | `n1-nio-<Tp\|A>` | 7,900 |

- **Timeouts:** g7's are the series' lines. `s221`'s is 3× T's run on the M3 Max (the slower host), and N1's is 3× v0.12c's A fixed-work run.
- **Sampling:**
  - **What:** one rank (the newest VASP process), main thread only, from its start to its end.
  - **How:** consecutive windows of 30 s, at one sample every 10 ms (macOS `sample`).
  - **One change from #98's plan:** it says once in the SCF steps and once in the forces. VASP's output is buffered, so a phase's start can't be seen while it runs, and a window placed by time could straddle two phases. So every window is kept, and each sample is assigned to its phase afterwards, from its own stack:
    - under `force_and_stress_`: the forces;
    - under a routine named `elmin…`: the SCF steps;
    - anything else (start-up, reading the WAVECAR, the end of the job): folded into the steps, as #81's rule folds the time outside `LOOP+` into them.
  - **Lost time:** `sample` symbolicates between windows, so a few seconds of each window's 30 go unsampled.
  - **Bias:** the sampled rank runs a little slower than the others, so its share in MPI is a lower bound.
- **Classes,** from the outermost frame below VASP's own code that is outside VASP's image or is one of libvmb's interposers:
  - **FFT:** FFTW, an interposed `dfftw_*`, or any FFT routine (ArmPL's, Accelerate's);
  - **ZGEMM, DGEMM, DGEMV:** by the routine's name, interposed or not;
  - **other BLAS and LAPACK:** any other BLAS, LAPACK or ScaLAPACK routine;
  - **MPI;**
  - **runtime:** any other library;
  - **unknown:** a frame `sample` could not name;
  - **VASP's own code:** no such frame.
  - **Per phase,** DGEMV is one class. Its split into strided, unit-stride and tiny calls is whole-run only, from the profiling build's per-call timings (`vmb_shapes.py`), which also give the interposed classes' whole-run times.
- **A class's share of a difference:**
  - **Phase times:** for a case, host and phase p (the steps, the forces, or both), A_p and T_p are the medians of the series' timed fixed-work runs on that host: RESULTS-v0.8 §2 on the M3 Max, RESULTS-v0.9 §2 on the M5 Pro. They are not g7's untimed runs.
  - **T's time per class:** t_c = s_c × T_p, where s_c is class c's share of phase p in the profiling run. Then u_c = t_c / A_p, and the u_c sum to 1/G_p, the inverse of T's gain in that phase.
  - **The fall in gain** from `b12` to a larger cell X is Δ = 1/G_X − 1/G_b12. Class c's share of it is (u_c(X) − u_c(`b12`)) / Δ.
  - **The machines in the forces:** per case profiled on both, Δ = 1/G_forces on the M5 Pro − 1/G_forces on the M3 Max, split the same way.
  - **A's samples** give A's class weights, reported beside; the split above doesn't need them.
- **Decision rule (#98's):** a cause is named only where one class accounts for at least 80% of the difference in question. Otherwise the shares are reported and the cause is given as not established.
- **N1:**
  - **The measure:** with A's and T's class times per phase (A's from its samples, and both phases' times from v0.12c's fixed work), d_c = (t_c − a_c) / A_p.
  - **Rule (no gate):** a class is named as where T loses only if it accounts for at least 80% of T's excess over A in a phase where T is slower. Otherwise the shares are reported.
- **Checks:** every run completes and declares its configuration (T's, or A's), with T's serving rules where the series has them; the profiling run's `LOOP+` over the series' T is reported.
- **Order:** on the MacBook, g7 runs in its chain (above). On the Mac mini, g7's four cases and N1 are queued in chain 2 after g3, with `s221`, the longest, last.
- **Size:** about 6–8 h per machine for g7 and 1.5 h for N1, from the series' times.

### v0.12e: the comparison under other run settings (#101; the plan's outline, 14 Dec 2026, before its runs)
The manuscript's limitations name one parallel layout (eight unbound ranks, `NCORE = 1`, `KPAR = 1`) and one set of projection and exchange settings (`LREAL = .FALSE.`, `PRECFOCK = Normal`, the exchange on the full k-point mesh). v0.12e asks whether the comparison holds at other settings a user would choose. It is a robustness check of the comparison, not a recommended layout or setting: the manuscript's comparison stays as it is, no setting is counted as a gain of SAASKI, and nothing in SAASKI changes. #101 holds each part's full plan.

| Part | Question | Hosts | Runs | Decision rule, fixed before the runs |
| --- | --- | --- | --- | --- |
| s1 | How each build's time and T's gain change with the number of ranks | both | `b12` and `g331g` HSE06 fixed work, one run per build and rank count: 4, 6, 8, 12 and 16 on the Mac mini (A, `ac-armpl` and T on `vasp_std`; A and T on `vasp_gam`), and 4, 8, 10 and 12 on the MacBook (A and T) | None: every rank count is reported beside the eight-rank figures |
| s2 | Whether the comparison holds at each build's best KPAR (v0.12d's g4 until 14 Dec 2026) | Mac mini | `b12` HSE06 fixed work for A, `ac-armpl` and T: KPAR 1, 2, 4 and 8 at eight ranks; and, at a build's fastest rank count in s1 if that isn't eight, each of KPAR 2, 4 and 8 that divides it | None: every KPAR is reported |
| s3 | Whether the comparison holds with each build at its own fastest layout | both | `b12` HSE06 fixed work, A B B A A B, each build at the fastest layout scanned for it: T against A and against `ac-armpl` on the Mac mini, T against A on the MacBook | None: the comparison at eight ranks and KPAR = 1 stays as it is, and best-against-best is reported beside it |
| s4 | Whether T's gain on the 108-atom cells holds with real-space projection | Mac mini | `g331s`, `g331g` and `v331`: the series' PBE single point and HSE06 fixed work with `LREAL = Auto` and nothing else changed, A against T, A B B A A B | The gain holds on a case and workload if its A→T is within 5% of the series' figure; otherwise both are reported as a dependence on the setting. The 5% is proposed, for the user to fix |
| s5 | Whether T's gain on `b12` holds with coarser exchange settings | Mac mini | `b12` HSE06 fixed work with `PRECFOCK = Fast`, and with `NKRED = 2`; A against T, A B B A A B | As s4's |

- **The values scanned are the user's choice.** Rank counts: 4, 6, 12 and 16 on the Mac mini (the user, 14 Dec 2026); 4, 10 and 12 on the MacBook (proposed, for the user to fix). Eight ranks is the series' layout.
- **Each scan includes its own eight-rank run,** so that no figure of a scan compares runs of different sessions. That run must be within 2% of the series' time for its build (v0.10's drift bound), or the difference is reported.
- **Checks:**
  - every run's observables against the same build's eight-rank or KPAR = 1 run, within 1 meV and 0.001 μB;
  - the launcher's gates on every run, memory included;
  - T's rank report kept at every layout;
  - in s4 and s5, each run's energy against the series' run is reported, not gated, since the setting changes the energy.
- **The rest as everywhere:** pairs are A B B A A B, n = 3, one VASP run at a time, nothing rerun; T is unchanged.
- **Each part's cases, labels and timeouts are recorded here before its runs.**
- **Machine time:** at most about 58 h on the Mac mini, and about 21 h on the MacBook (a guess). The estimates and their sources are in #101.

### v0.12f: three more held-out predictions, on both machines (#102; the plan's outline, 14 Dec 2026, before its runs)
#81's model has had two prospective tests, GaN (#83) and NiO (v0.12c), both on the Mac mini, on `vasp_std` and on binary compounds. v0.12f adds three held-out workloads and runs each on both machines: six more tests, with the first on the M3 Max, the first on `vasp_gam`, the first on ternary compounds and the first on a molecule.

- **The workloads are the user's choice (14 Dec 2026).** None is a system of the series, of #83 or of #96.
  - **P3, `vasp_std`: BiVO₄,** monoclinic scheelite, in its 12-atom primitive cell with a k-point mesh.
  - **P4, `vasp_gam`: CuGaS₂,** chalcopyrite, in a supercell at Γ: 64 atoms (2×2×1 of the 16-atom tetragonal cell) or 128 atoms (2×2×2).
  - **P5, `vasp_gam`: a small molecule in a cubic box,** at Γ. The molecule is proposed, for the user to fix: guanine (C₅H₅N₅O, 16 atoms), with the geometry of the GW100 benchmark set, used as published.
- **The crystals' structures are experimental and unrelaxed,** as GaN's and NiO's were. Each structure's source, the potentials and the candidate sizes are recorded here before the first run.
- **The rest is #83's, unchanged,** as in v0.12c: #81's model, T unretuned, HSE06 converged from a PBE precursor, and v0.8's settings and roles.
- **One prediction per machine, from that machine's own runs,** posted on #102 before that machine's T converged runs: six posts. A machine's T converged runs need its post confirmed on #102 within 24 h. A posted prediction is never edited.
- **Size of P3 and P4:** chosen on the Mac mini by v0.10b's rule, the larger candidate whose projected A converged run is 2–5 h: the k-point mesh for P3, the supercell for P4. The MacBook runs the same case.
- **Size of P5:** the box edge, 20, 25 or 30 Å. Proposed, for the user to fix: the largest box whose projected A converged run on the Mac mini is at most 1 h, or the 20 Å box if none is.
- **The 5% separation check is reported, not a stop.**
- **Success, per test, as #83's:** |S_obs / S_pred − 1| ≤ 5%, and S_pred closer to S_obs than the naive figure is. Every test is reported whatever it gives.
- **Runs, per workload and machine:** sizing, b1–b3, the prediction posted on #102, b5.
- **Machine time:** about 70 h on the Mac mini and about 84 h on the MacBook. Both are guesses; #102 has their basis.

## 2. v0.12a: D2 and D3 on the Mac mini (9–14 Dec 2026)
The data are `docs/data/v0.12a-runs.tsv` and `-summary.tsv`, with each run's `OUTCAR` and `OSZICAR` in `docs/data/outputs/v0.12a`. D2 and D3 are stages 2 and 7 of the chain that v0.11 started on 9 Dec 2026 (RESULTS-v0.11 §1). D1 is the MacBook's and has not run.

### In short
- **D2: on `g331s`, v0.8a's DGEMV rule doesn't help on the M5 Pro.** The comparison is T_d against T on `vasp_std`, `LOOP+`, n = 3, on the 108-atom TiO₂ cell. T_d is T with every DGEMV on Accelerate (§1).
  - **PBE:** T_d is 1.039× faster than T (698.0 ± 1.4 → 671.6 ± 1.5 s; pairs 1.038, 1.036, 1.044).
  - **HSE06 fixed work:** no difference is measured (1.001×; pairs 0.998, 1.002, 1.003).
  - **On the M3 Max the rule gained 1.34–1.41× on this PBE case** (v0.8a's G1, with that stage's builds; RESULTS-v0.8 §1).
- **D3: against the fastest fixed build tested on `b12`, T's converged gain is 1.294×.** The comparison is `ac-armpl` against T at 8×8×4, HSE06 to `EDIFF`, the whole job, n = 3: 24,125 ± 103 → 18,643 ± 39 s (pairs 1.300, 1.286, 1.296). Against `ac-neon` the same job gave 1.456× (a3, RESULTS-v0.10 §5).
- **Each figure is one case on one machine.** D2 covers one cell on `vasp_std`, and D3 one cell.
- **T is unchanged, and no default changes** (#93's rule). T_d is a diagnosis, built after a2's results.
- **Two things are missing:** D1, and the observables check of #93's agreement rule (see the rules below).

### The plan's rules, as met
| Rule (§1, #93) | Outcome |
| --- | --- |
| A B B A A B, n = 3, per case and functional | Met: three rotations of six runs. Every run completed the first time. |
| T is unchanged | Met: T's runs are `v09-t`, and they declare T's configuration. |
| T_d declares the route `all` and otherwise T's configuration | Met in all six T_d runs (the chain's check of each run). |
| D3's runs reach `EDIFF` | Met: 12 SCF steps in every run, for both builds. |
| Every pair `CPU A/B consistent` | Met: 9 of 9, by the chain's own `compare_runs.py` on the Mac mini. |
| Observables within 1 meV and 0.001 μB, as in v0.10 | **Not applied yet.** `compare_observables.py` needs each run's `vasprun.xml`, which is still on the Mac mini. In its place, for now, the pairs' `EIGENVAL` files are compared (Agreement, below). |
| D1 on a quiet MacBook | Not run. |
| The decision on a follow-up test is recorded | Not made (Still open, below). |

### D2: T_d against T on `g331s` (9 Dec 2026, 18:52–21:36 UTC)
- **12 timed runs in 2.7 h** (9,857 s), as estimated.
- **T_d against T,** `LOOP+` in seconds, mean ± SD of three runs per build, in a7's form:
  - T→T_d is mean T over mean T_d, with the pair ratios (2/1, 3/4, 6/5) as its spread;
  - F's times are a2's, so F ÷ T_d is across sessions;
  - A→T_d = A→S (v0.9b) × T→T_d, combined across stages.

  | Functional | T_d | T | T→T_d | Pairs | Whole job | F in a2 | F ÷ T_d | A→S (v0.9b) | A→T_d | T against a2 |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | PBE | 671.6 ± 1.5 | 698.0 ± 1.4 | **1.039×** | 1.038, 1.036, 1.044 | 1.039× | 680.2 | 1.013 | 1.063× | 1.104× | +0.8% |
  | HSE06 fixed work | 939.2 ± 3.7 | 940.4 ± 1.4 | **1.001×** | 0.998, 1.002, 1.003 | 1.001× | 990.2 | 1.054 | 1.762× | 1.764× | +0.7% |

- **What the route moves** (the rank reports, all eight ranks):
  - **PBE:** T sends 26,562,816 unit-stride DGEMV calls to OpenBLAS. All of them are above the rule's 1 MiB bound, and the run has no strided or small ones. T_d sends them to Accelerate.
  - **HSE06 fixed work:** T sends 2,968,704 such calls to OpenBLAS. The 819,092,736 strided calls go to the small-DGEMV fast path in both builds.
- **On PBE T takes 3.9% longer than T_d** (26.5 s). The builds' SDs are 0.2%, and the three pair ratios lie within 0.8% of each other.
- **On HSE06 fixed work the pairs straddle 1,** within T_d's SD of 0.4%.
- **Beside a7** (`vasp_gam`, RESULTS-v0.10 §5): there T_d was 1.34× faster than T on PBE, on both cases, and 1.014× and 1.015× on HSE06. On `vasp_std` the PBE effect has the same sign and is far smaller.
- **Beside a2:** T was 1.8% slower than F on this PBE case (F→S 0.982×). T_d's mean is 1.3% below F's a2 time, across sessions.
- **Beside v0.8a on the M3 Max:** sending these calls to OpenBLAS made `g331s` PBE 1.34–1.41× faster there (B′ against `v07r`, G1). Here the reverse route is the faster one, by 3.9%. D2 does not show why the machines differ, and T_d against T was not run on the M3 Max.

### D3: `ac-armpl` against T on `b12`, converged (13–14 Dec 2026, 01:12–12:51 UTC)
- **6 timed runs in 35.6 h** (128,316 s), against an estimate of about 36 h. Every run reached `EDIFF` in 12 SCF steps.
- **`ac-armpl` against T,** the whole job in seconds, mean ± SD of three runs per build, with a3's columns beside them:

  | `ac-armpl` | T | `ac-armpl`→S | Pairs | `LOOP+` | A→S (v0.9b) | A→`ac-armpl` | SAASKI's share | `ac-neon` in a3 | T against a3 |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | 24,125 ± 103 | 18,643 ± 39 | **1.294×** | 1.300, 1.286, 1.296 | 1.294× | 2.50× | 1.93× | 28% | 27,004 ± 873 | +0.5% |

  - A→`ac-armpl` = A→S ÷ 1.294, combined across stages, as a6's was. The share is ln 1.294 ÷ ln 2.50.
- **The builds' times spread little:** `ac-armpl`'s three runs span 0.9% and T's 0.4%.
- **The converged figure is close to a6's on fixed work:** 1.294× against 1.276×.
- **Against the fastest fixed build tested, SAASKI's own converged gain on `b12` is smaller than against F:** 1.29× against 1.46×, and 28% of the gain over A against 41%.
- **`ac-neon` beside `ac-armpl`,** across sessions: a3's `ac-neon` mean is 11.9% above `ac-armpl`'s here. That mean includes a3's slow first run. Without it the figure is 9.9%.
- **What D3 doesn't cover:** `ac-armpl` has no run on the MacBook, so a5's `b12` figure (1.48×) is against `ac-neon` only.

### Agreement
- **All nine pairs are `CPU A/B consistent`.** The verdict is the chain's, made on the Mac mini with `--fixed-work` on HSE06 fixed work and with `ac-armpl`'s runs declared as having no backend.
- **Recomputed on the fetched copies,** `compare_runs.py` gives the same differences and one complaint, the `POTCAR` that the copies lack:
  - **D2:** the energies are identical in all six pairs, and the forces differ by at most 1e-6 eV/Å.
  - **D3:** the energies differ by at most 1.3e-8 eV/atom, and the forces are identical.
- **Eigenvalues, in place of the observables check for now:** each pair's two `EIGENVAL` files agree on every band at every k-point. D2's are identical (504 band lines per file), and D3's differ by at most 1e-6 eV (2,520 band lines), the file's last printed digit. This comparison is not the planned one, and it has no moments (the cells are non-magnetic, as in a6 and a7).
- **T's checks passed on every run:** its declaration, no requests to the selected FFT library, and the same small-DGEMV counts in every run of a rotation (819,092,736 on `g331s` HSE06 for both builds, and 20,096,778,240 on `b12` for T).

### The host
- **A background process at 30% of a core or more is flagged in 15 of 18 runs,** at a run's opening or close: all 12 of D2's and 3 of D3's (runs 3, 4 and 5). They are Photos' analysis (`mediaanalysisd`), Spotlight (`mds_stores`), `fileproviderd`, `cloudd`, `launchd` and `stickersd`. Every run is kept.
- **The load before and after each run** was 8.0–9.5, with eight ranks.
- **T's own means moved little between sessions:** +0.8% and +0.7% against a2 on `g331s`, and +0.5% against a3 on `b12`.

### Still open in v0.12a
- **D1 has not run.** It is T_d against T on `vasp_gam`, on the MacBook, and needs a quiet MacBook in a window the user chooses.
- **The observables check is owed** for these nine pairs. It needs the runs' `vasprun.xml` from the Mac mini.
- **Whether a test of the DGEMV route is proposed for a later version is not decided.** The choice is the user's. Such a test would be fixed in advance, on cases the route was not found on (#93). T and its defaults are unchanged, and every reported gain stays T's.

## 3. v0.12b: PBE0 on `b12`, the Mac mini (11 Dec 2026)
The data are `docs/data/v0.12b-runs.tsv`, `-summary.tsv` and `-observables.tsv`, with each run's `OUTCAR` and `OSZICAR` in `docs/data/outputs/v0.12b`. This is e1, stage 4 of the chain that v0.11 started on 9 Dec 2026 (RESULTS-v0.11 §1). Its repeat on the M3 Max has not run.

### In short
- **On PBE0, T is 2.754× faster than the stock build on `b12`.** The comparison is A against T on `vasp_std`, fixed work (two SCF steps and the forces, from `W-b12`), `LOOP+`, n = 3: 4,650.5 ± 8.6 → 1,688.8 ± 3.2 s (pairs 2.751, 2.753, 2.757). The whole job gives 2.753×.
- **That is the HSE06 series' gain on the same cell, within what sessions differ by.** v0.9b's HSE06 figure there is 2.781×, from another session.
- **It is one 12-atom cell on one machine, at fixed work.** No PBE0 run goes to convergence, and no other cell was run.
- **The case is the series' HSE06 case with `HFSCREEN = 0`,** and nothing else changed. T is unchanged.

### The plan's rules, as met
| Rule (§1, #99) | Outcome |
| --- | --- |
| The series' fixed-work design with `HFSCREEN = 0`, from `W-b12` | Met: `b12-k664-pbe0-fw`, two SCF steps in every run. |
| A B B A A B, n = 3 | Met. Every run completed the first time. |
| Every pair `CPU A/B consistent` (`--fixed-work`) | Met: 3 of 3 (the chain's check files). |
| Observables within 1 meV and 0.001 μB | Met: every observable agrees in all three pairs. |
| The repeat on the M3 Max | Not run. |

### A against T (09:57–15:14 UTC)
- **6 timed runs in 5.3 h** (19,037 s), against #99's estimate of about 5 h.
- **`LOOP+` in seconds,** mean ± SD of three runs per build, with the HSE06 series' figure on the same cell beside it:

  | Functional | A | T | A→T | Pairs | Whole job | Session |
  | --- | --- | --- | --- | --- | --- | --- |
  | PBE0 | 4,650.5 ± 8.6 | 1,688.8 ± 3.2 | **2.754×** | 2.751, 2.753, 2.757 | 2.753× | this one |
  | HSE06 | 4,548.5 ± 25.4 | 1,635.7 ± 0.6 | 2.781× | 2.777, 2.767, 2.798 | — | v0.9b (RESULTS-v0.9 §2) |

- **The two functionals' gains are 1.0% apart,** and the HSE06 row is from another session. T's own HSE06 time on this cell moved by 3% between v0.9b and v0.10 (1,684.2 s in a2 and 1,689.7 s in a6, RESULTS-v0.10 §5). So v0.12b does not show that the PBE0 gain is smaller than the HSE06 one: the two were not measured in one session.
- **T takes the same time on PBE0 as on HSE06:** its PBE0 mean is within 0.3% of its HSE06 means in a2 and a6, across sessions. A has no HSE06 run later than v0.9b's to compare.
- **T serves PBE0 as it serves HSE06** (the rank reports, all eight ranks):
  - 2,426,941,440 strided DGEMV calls go to the small-DGEMV fast path in each run. That is the count of a6's HSE06 runs;
  - 527,232 small unit-stride DGEMV calls go to Accelerate, and no DGEMV goes to OpenBLAS;
  - 2,866 ZGEMM calls are routed to Accelerate;
  - no request reaches the selected FFT library, and there are no fallbacks.

### Agreement
- **All three pairs are `CPU A/B consistent`** (`compare_runs.py --fixed-work`), with identical energies and forces.
- **Every observable agrees** (`compare_observables.py`): the band edges and the gap are identical in each pair. The cell is non-magnetic, so no moments are compared.
- **The chain's own check passed on every pair** (`e1: every check passed`).

### The host
- **A background process at 30% of a core or more is flagged in 4 of 6 runs,** at a run's opening or close: Photos' analysis (`mediaanalysisd`) and Spotlight (`corespotlightd`). Every run is kept.
- **The load before and after each run** was 8.2–10.5, with eight ranks.
- **The builds' SDs are 0.2%.**

### Still open in v0.12b
- **The repeat on the M3 Max has not run** (§1, #99). Until it does, PBE0 has one machine.
- **No PBE0 run to convergence is planned.**

## 4. v0.12c: the second held-out prediction, NiO on the Mac mini (11–13 Dec 2026)
**The posted prediction was 1.3% from the observation, and both say that T is slower than the stock build on this workload.** S's converged runs gave **0.967×** against the **0.979×** posted on #96 before them (−1.26%). The naive figure, 0.949×, was 1.92% off. By the rule fixed in advance the test passes. It could not separate the model from the naive figure, though (b5, below).

The data are `docs/data/v0.12c-runs.tsv`, `-summary.tsv`, `-pairs.tsv` and `-prediction.tsv`, with each timed run's `OUTCAR` and `OSZICAR` in `docs/data/outputs/v0.12c`. This is stage 6 of the chain that v0.11 started on 9 Dec 2026 (RESULTS-v0.11 §1). S is T (`v09-t`), and A is the stock build (`v09-off`).

### In short
- **On NiO, converged HSE06 takes T 3.4% longer than the stock build.** The whole job, n = 3 per build, 12 SCF steps in every run: 10,524.7 ± 93.6 s (A) against 10,883.3 ± 15.3 s (S), or 0.967×.
- **#81's model said so before S's converged runs:** S_pred 0.9794×, posted at 13:13:58 UTC on 12 Dec 2026, against S_obs 0.9671×.
- **The fixed work alone points the other way.** Its `LOOP+` is 1.086× faster with T. T gains 1.41× on the forces and loses on the SCF steps (0.949×), and the forces are 39% of the fixed work but 9.5% of a converged run.
- **The success rule passes in both parts, by the comparison fixed in advance.** Its second part, that S_pred is closer than the naive figure, does not hold up when A's runs are varied: it rests on A's first converged run. That reading was made after the result.
- **It is one workload on one machine.** Why T's SCF steps are slower here was not investigated.
- **One check is missing:** the nine converged pairs have no `compare_runs.py` verdict and no observables check yet (Agreement, below).

### The plan's rules, as met
| Rule (§1, #96) | Outcome |
| --- | --- |
| The workload and inputs are recorded before any timed run | Met for the case and the mesh rule (§1). The mesh the rule chose, 6×6×6, was fixed on 11 Dec 2026 at 21:22 UTC, before b1, in the run directory. It reaches this document only now. |
| #81's model unchanged, T not retuned | Met. |
| The naive and weighted estimates differ by at least 5% | **Not met:** 2.88% at b1's check and 3.22% at the prediction. §1 makes this check a report and not a stop, so NiO was kept. #96's own text says the fallback is used instead; the two texts differ, and the runs followed §1. |
| The prediction is posted before the first S converged run | Met: posted at 13:13:58 UTC, and S's first converged run was launched at 13:14:00 UTC. |
| n = 3 converged runs per build, each to `EDIFF` | Met: 12 SCF steps in every run. |
| Every pair `CPU A/B consistent` | Met for b2's three pairs. **Not shown yet for the nine converged pairs** (Agreement). |
| Observables within 1 meV and 0.001 μB | Met for b2's three pairs. **Not applied yet to the converged pairs.** |
| Success, part 1: \|S_obs / S_pred − 1\| ≤ 5% | Met: 1.26%. |
| Success, part 2: S_pred closer to S_obs than the naive figure | Met by the comparison fixed in advance (1.26% against 1.92%). It is not robust to A's runs (b5). |

### The sizing step and b1 (11–12 Dec 2026, 20:19–00:16 UTC): untimed
- **The sizing step chose the Γ-centred 6×6×6 mesh** by v0.10b's rule (§1), at 21:22 UTC on 11 Dec 2026, before b1.
- **Its runs and b1 are untimed** (RESULTS-v0.10 §1, #96). Their times are not reported here, and their outputs are not exported.
- **The rule's 2–5 h is met by the timed runs:** A's converged runs took 2.91–2.95 h each.
- **b1** (`G1-nio-k666-A`) reached `EDIFF` in 12 SCF steps, with the energy and moments of b3's runs.
- **The separation check, from b1:** with v0.9b's `b12` speedups (2.408 and 3.408), the weighted figure is 2.477× and the naive 2.408×, **+2.88%: under 5%.** It is reported, and NiO was kept (§1).

### b2: fixed work (12 Dec 2026, 00:16–04:27 UTC)
A S S A A S, mean ± SD of three runs per build, in seconds. The steps are ΣLOOP, as #81's model takes them.

| | `LOOP+` | The steps (ΣLOOP) | After the steps |
| --- | --- | --- | --- |
| A (`v09-off`) | 2,608.7 ± 1.0 | 1,603.0 | 1,005.7 |
| S (`v09-t`) | 2,401.6 ± 1.7 | 1,689.4 | 712.2 |
| Speedup | **1.086×** (pairs 1.087, 1.086, 1.086) | **0.949×** (s_steps) | **1.412×** (s_after) |

- **T's SCF steps are slower than the stock build's:** two steps take 86 s more (5.4%). The time after the steps, mostly the forces, falls by 293 s.
- **S's checks:** its declaration, no requests to the selected FFT library and no fallbacks, and 686,240,832 small-DGEMV calls in each run. No DGEMV goes to OpenBLAS, and 1,536 ZGEMM calls are routed to Accelerate.
- **Agreement:** all three pairs are `CPU A/B consistent` (`compare_runs.py --fixed-work`) with all 14 observables agreeing, by the chain's check on the Mac mini. The energies and forces are identical.

### b3: A converged (12 Dec 2026, 04:27–13:13 UTC)
- **Three runs,** each reaching `EDIFF` in 12 SCF steps: whole job 10,632.8, 10,472.8 and 10,468.6 s (10,524.7 ± 93.6 s). The first is 1.5% above the other two.
- **The weights:** the time after the steps is 9.5% of each run, so w_steps 0.9050 and w_after 0.0950.
- **b1–b3 took 15.9 h** (57,067 s).

### b4: the prediction (12 Dec 2026, 13:13 UTC)
- **Posted on #96** at 13:13:58 UTC ([comment](https://github.com/angzeli/vasp-saaski/issues/96#issuecomment-7652209429)), with the prediction file's sha256 (`c1e955e9…`). S's first converged run was launched after it, at 13:14:00 UTC.
- **S_pred = 1 / (w_steps / s_steps + w_after / s_after) = 0.9794×.**
- **The naive figure** (s_steps) is 0.9489×, so the two are **3.22%** apart. That is below the 5% of the plan's check, so the success rule's second part decides over a narrow band: S_obs had to exceed 0.9642× for S_pred to be the closer.
- **The range figure:** 0.9676–0.9930× for 8–20 SCF steps (0.9793× at 12).
- **Recomputed here from the exported runs,** every figure of the post is reproduced to four decimals.

### b5: S converged and the drift run (12–13 Dec 2026, 13:14–01:12 UTC)
- **Three S runs,** each reaching `EDIFF` in 12 SCF steps, as A's did: whole job 10,865.8, 10,890.0 and 10,894.1 s (10,883.3 ± 15.3 s).
- **S_obs** = 10,524.7 ÷ 10,883.3 = **0.9671×** (whole job, b3 against b5).

  | Figure | Value | S_obs against it |
  | --- | --- | --- |
  | S_pred, posted before b5 | 0.9794× | **−1.26%** |
  | The naive figure (s_steps) | 0.9489× | +1.92% |
  | The range figure | 0.9676–0.9930× | just below it |

- **Both parts of the success rule pass, by the comparison fixed in advance:** |S_obs / S_pred − 1| = 1.26%, inside 5%, and S_pred is closer to S_obs than the naive figure is.
- **Where the 1.26% comes from:** the converged runs' own speedup on the steps is 0.937×, below the fixed work's 0.949×. After the steps it is 1.399× (fixed work 1.412×).
- **The drift run** (`Gc-nio-k666-7-A`, after S's runs): 12 SCF steps, whole job 10,448.2 s, −0.73% against b3's mean. A's four timed converged runs span 10,448.2–10,632.8 s, 1.8%. With the drift run counted in A's mean, S_obs is 0.9653× (−1.44%, and +1.73% from the naive figure).
- **Added after the result: the rule's second part rests on A's first converged run.**
  - That run is 1.5% above A's runs 2 and 3, and the drift run is below both.
  - Without it, S_obs is 0.9621× (runs 2 and 3) or 0.9614× (with the drift run): 1.8% from S_pred and 1.3–1.4% from the naive figure. The naive figure is then the closer.
  - The standard error of A's mean is 0.5%, and S_obs is 0.3% above the midpoint of the two figures.
  - So these runs do not settle which figure is the closer. The first part holds in every variant, and so does the sign: T is slower.
- **S's checks** as in b2, with 2,243,872,064 small-DGEMV calls and 6,656 routed ZGEMM calls in each run.
- **Mac mini time:** b5 took 12.0 h (43,107 s), and the stage 28.9 h from the sizing step on.

### Agreement
- **b2's three pairs:** `CPU A/B consistent`, with all 14 observables agreeing (the chain's check, as the post lists it).
- **The nine converged pairs** (each S run against each of A's three) have no verdict in the fetched logs, and `compare_observables.py` needs each run's `vasprun.xml`, which is still on the Mac mini. On the fetched copies, `compare_runs.py` complains only of the `POTCAR` they lack, and gives:
  - identical energies and forces in all nine pairs, and between A's first run and the drift run;
  - eigenvalues within 1e-6 eV over every band, k-point and spin (`EIGENVAL`, 1,024 band lines), the file's last printed digit;
  - identical moments: ±1.684 μB on the two Ni and 0 on the O, total 0, the antiferromagnetic state in every run.
- **This is less than the plan asked for** on the converged pairs, and the planned checks are owed.

### The host
- **A background process at 30% of a core or more is flagged in 8 of 13 timed runs,** at a run's opening or close: Photos' analysis (`mediaanalysisd`), Spotlight (`mds_stores`) and `fileproviderd`.
  - **b2:** S's three runs, and none of A's.
  - **b3 and b5:** A's three converged runs and the drift run, and one of S's three (run 4).
- **The flags do not explain A's slow first run:** all four of A's converged runs are flagged, the fastest among them.
- **The load before and after each run** was 7.9–9.1, with eight ranks.

### Beside GaN
| Workload | S_pred | The naive figure | S_obs | S_obs against S_pred | S_obs against the naive figure |
| --- | --- | --- | --- | --- | --- |
| GaN, `gan16-k445` (v0.10b, RESULTS-v0.10 §6) | 1.7592× | 1.6961× | 1.7527× | −0.37% | +3.34% |
| NiO, `nio-k666` | 0.9794× | 0.9489× | 0.9671× | −1.26% | +1.92% |

- **Both predictions are inside 5%,** and in both S_obs lies between the naive figure and S_pred.
- **On GaN the model was clearly the closer. On NiO it is not clearly so** (b5).
- **NiO is the first converged HSE06 comparison with A in which T loses.** The earlier ones were gains: 2.58× and 1.23× on the M3 Max (RESULTS-v0.8 §3), 2.50× and 1.22× on the Mac mini (RESULTS-v0.9 §2) and 1.753× on GaN.
- **The fixed work would have given the wrong sign here** (1.086×). The model's weighting of the phases is what turns it into a loss.

### Still open in v0.12c
- **The planned checks of the nine converged pairs,** which need the runs' files from the Mac mini.
- **Why T's SCF steps are slower on NiO.** No profile was taken. Every DGEMV went to Accelerate, and the selected FFT library served no plan; nothing more is known.
- **T is unchanged,** and nothing was retuned on this workload.

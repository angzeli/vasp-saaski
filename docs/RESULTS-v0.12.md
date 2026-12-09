# v0.12 results: what v0.11 held beyond `vasp_ncl`

**Status: plans only. They were written on 8 and 9 Dec 2026, before their runs, and first committed in `RESULTS-v0.11.md` (9455517 for D1–D3, 47c801e for the chain's other stages, a1ef77e for the referee questions). They moved here on 9 Dec 2026, when the user narrowed v0.11 to `vasp_ncl`. No result is reported yet.**

v0.12 takes the stages of v0.11 that don't concern `vasp_ncl`: the three runs deferred from v0.10a, a second hybrid on `vasp_std`, a second prospective test of #81's model, and the questions the manuscript leaves open. v0.12.0 is the release behind ChemRxiv version 3 and the journal submission (#85).

| Stage | Purpose | Host | Tracking | Name before the split |
| --- | --- | --- | --- | --- |
| v0.12a | Three runs deferred from v0.10a (D1–D3) | MacBook (D1), Mac mini (D2, D3) | #93 | v0.11c |
| v0.12b | A second hybrid on `vasp_std`: PBE0 on `b12` (e1) | Mac mini | #99 | v0.11e, its e1 |
| v0.12c | A second held-out converged HSE06 prediction | Mac mini | #96 | v0.11f |
| v0.12d | What a referee will ask: the strided DGEMV signature, concurrency, T's parts over a direct link, each build's best KPAR, and VASP's fftlib | both (replays); Mac mini (VASP) | #98 | v0.11g |
| v0.12e | The summary, the data export and the v0.12.0 release | — | #100 | — |

- **The plans below are word for word those of `RESULTS-v0.11.md`,** apart from the stage names and the cross-references the move needs.
- **The Mac mini's runs of v0.12a–c are part of one chain,** started on 9 Dec 2026 as v0.11's Part 2 (`tools/run11all.zsh`; RESULTS-v0.11 §1 has its order and rules). They are its stages 2 (D2), 4 (e1), 6 (NiO) and 7 (D3).
- **Names made before the split are kept:** the run labels, the logs, the tools (`chain11d.zsh`, `chain11f.zsh`) and the run directory (`~/vasp-runs/v0.11`). Text written by those tools says "v0.11f" for v0.12c.
- **The labels inside a stage are unchanged:** D1–D3, e1, b1–b5 and g1–g5.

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

### v0.12c: the second held-out prediction (#96; stage 6 of the chain)
- **The case:** NiO, rock salt from COD 4329325 (Malingowski et al., *Inorg. Chem.* 51, 6096 (2012), doi:10.1021/ic202715c; a = 4.1771 Å), in its antiferromagnetic AFM-II rhombohedral 4-atom cell.
  - **Starting moments:** Ni ±2 μB.
  - **Settings:** v0.8's settings and roles, with the `Ni_pv` and `O` potentials.
  - **Mesh:** Γ-centred 4×4×4 or 6×6×6, chosen by v0.10b's rule (the larger whose projected A converged run is 2–5 h).
  - **The rest is #83's, unchanged:** #81's model, and T unretuned. The 5% separation check is reported, not a stop.
- **Runs:** sizing, b1–b3, the prediction posted on #96, b5. The T converged runs need the post confirmed on #96 within 24 h.

### v0.12d: the questions the manuscript leaves open (#98; the plan's outline, 9 Dec 2026, before its runs)
Four questions a referee will ask, which no earlier stage of v0.11 or v0.12 measures, and a fifth: VASP ships its own FFTW plan cache, fftlib (Wende, Marsman and Steinke, CUG 2016), which no build here has used. #98 holds each part's full plan.

| Part | Question | Hosts | Runs | Decision rule, fixed before the runs |
| --- | --- | --- | --- | --- |
| g1 | What in the strided DGEMV signature makes OpenBLAS slow | both | Replay, no VASP. The augmentation DGEMVs (324×9 and 324×25, trans N and T), `incx` and `incy` 1 or 2 and `beta` zero or one, on OpenBLAS, Accelerate and libvmb's kernel, at 1 and 8 processes, in cache | A factor is the cause if changing it alone from `vasp_gam`'s signature gives at least 80% of the log-ratio between the two signatures on OpenBLAS |
| g2 | Why Accelerate slows when eight processes call it at once | both | Replay, no VASP. v0.9c's calibration classes at 1, 2, 4, 6 and 8 processes, warm and cold | Aggregate throughput "plateaus" or "grows", by thresholds the user fixes before the runs (#98 proposes them) |
| g3 | How T's gain over `ac-armpl` divides among its parts | Mac mini | `b12` HSE06 fixed work: rungs `ac-armpl`, libvmb with the plan cache and the tiny-DGEMV path off, the same with the cache on, and T. Each adjacent pair A B B A A B | The three steps' product must reproduce a6's 1.276× within 2% (v0.10's drift bound), or the division is reported as not closed |
| g4 | Whether the comparison holds at each build's best KPAR | Mac mini | `b12` HSE06 fixed work, KPAR 1, 2, 4 and 8 for A, `ac-armpl` and T; then T against each, A B B A A B, at each build's fastest KPAR | None: the KPAR = 1 comparison stays as it is, and best-against-best is reported beside it |
| g5 | How SAASKI's plan cache compares with VASP's fftlib | MacBook (build), Mac mini (runs) | A bounded feasibility step (build with fftlib, changing only `makefile.include`; show plan reuse; agreement with A); then that build against its twin and against T, on `b12` and `g331g` HSE06 fixed work | Step 1 passes or stops with its reason; the fftlib build is a reference only |

- **g3's R1/R0 is not the interposer alone.** Below the ZGEMM shape rule, and for every BLAS or LAPACK routine libvmb doesn't interpose, the libvmb rungs call OpenBLAS where `ac-armpl` calls Accelerate (§1 of RESULTS-v0.10). That step is reported with those counts.
- **No replay runs on a host while a timed chain runs there.** g1 and g2 run on the Mac mini after Part 2 (RESULTS-v0.11 §1), or on the MacBook when it is idle. g3–g5 follow Part 2 on the Mac mini.
- **The rest as everywhere:** none of it is part of #86's gate; T's defaults don't change; pairs are A B B A A B, n = 3, one VASP run at a time, nothing rerun, with every agreement check of RESULTS-v0.11 §1.
- **Machine time on the Mac mini after Part 2:** about 1.5–2 days. The estimates and their sources are in #98.

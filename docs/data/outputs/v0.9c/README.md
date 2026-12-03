# v0.9c outputs

`OUTCAR` and `OSZICAR` of the 74 VASP runs of v0.9c, U against T (#38, #12), where U is T's code with each per-machine choice derived again:
- **step 4's 54 runs on the Mac mini** (M5 Pro), window W7, from 2 Dec 2026, 16:25 UTC, to 3 Dec 2026, 17:51 UTC;
- **the census's 8 untimed runs on the Mac mini** (window W2, 25 Nov 2026), whose rank profiles gave U's calibration its shapes;
- **step 2's 12 runs on the MacBook Pro** (M3 Max), 2–3 Dec 2026: T against U with the M3 Max's own choices.

Results: [`docs/RESULTS-v0.9.md`](../../../RESULTS-v0.9.md) §1 and §3.
- **Extracts of the runs:** `docs/data/v0.9c-runs.tsv`, `v0.9c-observables.tsv`, `v0.9c-summary.tsv` and `v0.9c-energy.tsv`, each with a host column.
- **The replays with no VASP:** `v0.9c-calibration.tsv`, `v0.9c-replays.tsv`, `v0.9c-replay-hosts.tsv` and `v0.9c-fft-replays.tsv`.

## Builds

| Letter | Manifests (std, gam) | What it is |
| --- | --- | --- |
| A (`Ue`) | `v09-t`, `v09g-t` | T, the final configuration of v0.8, relinked on the Mac mini |
| B (`Ue`) | `v09-u`, `v09g-u` | U: libvmb at `0b4ddc7` with the Mac mini's routing table, FFT selection and wisdom, and the tiny DGEMV path in mode `kernel-strided`, relinked from T's objects |
| T (`N`) | `v09-tp`, `v09g-tp` | T's profiling build, which writes rank profiles |
| A (`Kc`) | `v08d1` | T on the MacBook |
| B (`Kc`) | `v09m3` | U-M3: U's code with the M3 Max's own table, `select-m3max-v1.txt` and mode `kernel` |

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `Ue-<system>-pbe-<n>-<A\|B>` | PBE single point | A B B A A B | U against T on PBE: `g331g`, `v331`, `c14`, `b12` |
| `Ue-<system>-hse-<n>-<A\|B>` | HSE06 fixed work | A B B A A B | U against T on HSE06: the same four, and `s221` |
| `N-<system>-<pbe\|hse>-T` | PBE single point or HSE06 fixed work | one run each | the census, untimed: their times are not measurements |
| `Kc-b12-<pbe\|hse>-<n>-<A\|B>` | `b12`'s PBE single point and HSE06 fixed work | A B B A A B | step 2, on the MacBook: U-M3 against T |

- **Pairs:** the ratio's spread comes from the adjacent pairs, runs 1 and 2, 4 and 3, 5 and 6.
- **A is T here,** not the OpenBLAS start of v0.8's patches. The extracts' speedup column is T's time over U's (or U-M3's).
- **`c14` and `b12` HSE06** are near-controls: U's choices change almost none of their calls.

## Reading a label

`Ue-<system>-<functional>-<n>-<build>`, for example `Ue-s221-hse-6-B`:
- **`Ue`:** v0.9c's step 4 (U against T). `Kc` is step 2, and `N` the census.
- **System:** one of the codes below.
- **Functional:** `pbe` is a PBE single point, `hse` is HSE06 fixed work (2 SCF steps and then the forces).
- **`<n>`:** the run's position in the group's order, counted from 1.
- **Build:** one letter, as in the builds table.

## Systems

| Code | System |
| --- | --- |
| `g331g` | TiO2, the 3×3×1 cell (108 atoms) at the Γ point, spin on, `vasp_gam` |
| `v331` | the 3×3×1 cell with one O vacancy: 107 atoms, Γ point, spin on, `vasp_gam` |
| `c14` | Co3O4, the 14-atom primitive cell, 4×4×4 k-points, spin on, `vasp_std` |
| `b12` | anatase TiO2, the 12-atom cell, 6×6×4 k-points, `vasp_std` |
| `s221` | TiO2, the 2×2×1 cell (48 atoms), 3×3×4 k-points, `vasp_std` |

The index, [`../README.md`](../README.md), explains how the codes are formed and what each case is.

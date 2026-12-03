# v0.9c outputs

`OUTCAR` and `OSZICAR` of the 54 runs of v0.9c's step 4, window W7 on the Mac mini (M5 Pro), from 2 Dec 2026, 16:25 UTC, to 3 Dec 2026, 17:51 UTC: T against U, where U is T's code with each choice derived on the Mac mini (#38, #12). Results: [`docs/RESULTS-v0.9.md`](../../../RESULTS-v0.9.md) §3. Extracts: `docs/data/v0.9c-runs.tsv`, `docs/data/v0.9c-observables.tsv` and `docs/data/v0.9c-summary.tsv`. The FFT wisdom replay of the same stage, with no VASP, is `docs/data/v0.9c-fft-replays.tsv`.

## Builds

| Letter | Manifests (std, gam) | What it is |
| --- | --- | --- |
| A | `v09-t`, `v09g-t` | T, the final configuration of v0.8, copied to the Mac mini unchanged |
| B | `v09-u`, `v09g-u` | U: libvmb at `0b4ddc7` with the Mac mini's routing table, FFT selection and wisdom, and the tiny DGEMV path in mode `kernel-strided`, relinked from T's objects |

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `Ue-<system>-pbe-<n>-<A\|B>` | PBE single point | A B B A A B | U against T on PBE: `g331g`, `v331`, `c14`, `b12` |
| `Ue-<system>-hse-<n>-<A\|B>` | HSE06 fixed work | A B B A A B | U against T on HSE06: the same four, and `s221` |

- **Pairs:** the ratio's spread comes from the adjacent pairs, runs 1 and 2, 4 and 3, 5 and 6.
- **A is T here,** not the OpenBLAS start of v0.8's patches. The extracts' speedup column is T's time over U's.
- **`c14` and `b12` HSE06** are near-controls: U's choices change almost none of their calls.

## Reading a label

`Ue-<system>-<functional>-<n>-<build>`, for example `Ue-s221-hse-6-B`:
- **`Ue`:** v0.9c's step 4 (U against T).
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

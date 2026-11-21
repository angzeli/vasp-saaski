# v0.8d outputs

`OUTCAR` and `OSZICAR` of v0.8d's 38 runs (19–20 Nov 2026). v0.8d added a fast path for
the very small DGEMV calls of the exchange augmentation, and checked the baseline against
stock VASP. Results: [`docs/RESULTS-v0.8.md`](../../../RESULTS-v0.8.md) §2.4. Extract:
`docs/data/v0.8d-runs.tsv`.

## Builds

| Letter | Manifests (std, gam) | What it is |
| --- | --- | --- |
| S | `v08c1`, `v08c1g` | v0.8c's configuration |
| T | `v08d1`, `v08d1g` | S plus the tiny-DGEMV fast path. The final configuration of v0.8 |
| A | `v08g-off` | the v0.5 OpenBLAS start: the interposer with everything off |
| K | `none` | stock `vasp_gam`, with no interposer |

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `D1-b12-hse-<n>-<S\|T>` | HSE06 fixed work | S T T S S T | gate D1: T faster than S on the 12-atom cell |
| `D2-g331g-hse-<n>-<S\|T>` | HSE06 fixed work | S T T S S T | gate D2: T no slower than S on the Γ-point cell |
| `D3-c14-hse-<n>-<S\|T>` | HSE06 fixed work | S T T S S T | gate D3: the same on Co3O4 |
| `D4-b12-pbe-<n>-<S\|T>`, `D4-g331g-pbe-<n>-<S\|T>` | PBE single point | S T T S S T | gate D4: T level with S on PBE, where the path serves no call |
| `E-g331g-hse-<n>-<A\|K>`, `E-g331g-pbe-<n>-<A\|K>` | HSE06 fixed work, PBE single point | A K K A | check E: stock `vasp_gam` against A, so that A is a fair baseline for the Γ-point cases |

## Reading a label

`<group>-<system>-<functional>-<n>-<build>`, for example `D1-b12-hse-2-T`:
- **Group:** the gate or step, as in the runs table.
- **System:** one of the codes below.
- **Functional:** `pbe` is a PBE single point, `hse` is HSE06 fixed work (2 SCF steps and
  then the forces).
- **`<n>`:** the run's position in the group's order, counted from 1.
- **Build:** one letter, as in the builds table.

Runs without a functional and position (`W-`, `P-`, `R-`, `N-`) are single runs, not
members of a rotation.

## Systems

| Code | System |
| --- | --- |
| `b12` | anatase TiO2, the 12-atom cell, 6×6×4 k-points, `vasp_std` |
| `g331g` | the same cell and inputs, run with `vasp_gam` |
| `c14` | Co3O4, the 14-atom primitive cell, 4×4×4 k-points, spin on, `vasp_std` |

The index, [`../README.md`](../README.md), explains how the codes are formed and what
each case is.

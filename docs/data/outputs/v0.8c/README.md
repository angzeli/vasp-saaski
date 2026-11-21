# v0.8c outputs

`OUTCAR` and `OSZICAR` of v0.8c's 47 runs (19 Nov 2026). v0.8c let the interposer choose
the FFT library per transform kind and grid, from a selection file made on the machine.
Results: [`docs/RESULTS-v0.8.md`](../../../RESULTS-v0.8.md) §2.3. Extract:
`docs/data/v0.8c-runs.tsv`.

## Builds

| Letter | Manifests (std, gam) | What it is |
| --- | --- | --- |
| A | `v06a-off`, `v08g-off` | the v0.5 OpenBLAS start: the interposer with everything off |
| C | `v08b1`, `v08b1g` | v0.8b's configuration |
| S | `v08c1`, `v08c1g` | C plus the FFT library selection. v0.8c's configuration |
| — | `v08c1gp` | S built with profiling, for the census runs only |

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `N-g331g-hse`, `N-g331g-pbe` | HSE06 fixed work, PBE single point | — | the census: profiled, untimed runs of S (`docs/data/v0.8c-census.tsv`) |
| `H1-g331g-hse-<n>-<A\|C\|S>` | HSE06 fixed work | A C S S C A A C S | gate H1: S against C and A on the Γ-point cell |
| `H2-v331-hse-<n>-<A\|C\|S>` | HSE06 fixed work | A C S S C A A C S | gate H2: the same on the vacancy cell |
| `P1-g331g-pbe-<n>-<C\|S>` | PBE single point | C S S C C S | gate P1: S against C on PBE |
| `B12-b12-pbe-<n>-<C\|S>` | PBE single point | C S S C C S | S changes nothing on the 12-atom cell |
| `B12-b12-hse-1-C`, `B12-b12-hse-2-S` | HSE06 fixed work | C S | the same on HSE06, one pair |
| `C14-c14-pbe-<n>-<C\|S>` | PBE single point | C S S C C S | S against C on Co3O4 |
| `C14-c14-hse-<n>-<C\|S>` | HSE06 fixed work | C S S C C S | the same on HSE06 |
| `Pc-s221` | the HSE06 probe | — | 1 SCF step and the forces on `s221`, on S (not a gate) |

## Reading a label

`<group>-<system>-<functional>-<n>-<build>`, for example `H1-g331g-hse-9-S`:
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
| `s221` | TiO2, the 2×2×1 supercell: 48 atoms, 3×3×4 k-points, `vasp_std` |
| `g331g` | the same cell and inputs, run with `vasp_gam` |
| `v331` | the 3×3×1 cell with one O vacancy: 107 atoms, Γ point, spin on, `vasp_gam` |
| `c14` | Co3O4, the 14-atom primitive cell, 4×4×4 k-points, spin on, `vasp_std` |

The index, [`../README.md`](../README.md), explains how the codes are formed and what
each case is.

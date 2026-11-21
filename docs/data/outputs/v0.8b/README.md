# v0.8b outputs

`OUTCAR` and `OSZICAR` of v0.8b's 51 runs (18–19 Nov 2026). v0.8b extended the FFT plan
cache to the real-to-complex plans `vasp_gam` makes, so that the Γ-point cases keep their
FFT gain, and timed the larger cells with probes. Results:
[`docs/RESULTS-v0.8.md`](../../../RESULTS-v0.8.md) §2.2. Extract: `docs/data/v0.8b-runs.tsv`.

## Builds

| Letter | Manifests (std, gam) | What it is |
| --- | --- | --- |
| A | `v06a-off`, `v08g-off` | the v0.5 OpenBLAS start: the interposer with everything off |
| R | `v08s3`, `v08s3g` | v0.8a's configuration (B‴): the plan cache holds complex 3D plans only |
| C | `v08b1`, `v08b1g` | R with real-to-complex and complex-to-real 3D plans cached too. v0.8b's configuration |
| D | `v08b2g` | C with DGEMM on OpenBLAS instead of Accelerate |

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `F1-g331g-hse-<n>-<A\|R\|C>` | HSE06 fixed work | A R C C R A A R C | gate F1: C against A and against R on the Γ-point cell |
| `F2-v331-hse-<n>-<A\|R\|C>` | HSE06 fixed work | A R C C R A A R C | gate F2: the same on the vacancy cell |
| `F3-b12-hse-<n>-<R\|C>` | HSE06 fixed work | R C C R R C | gate F3: C changes nothing on `vasp_std` |
| `F3p-b12-pbe-<n>-<R\|C>` | PBE single point | R C C R R C | the same on PBE |
| `G4-g331g-pbe-<n>-<A\|C\|D>` | PBE single point | A C D D C A A C D | gate G4: whether DGEMM should move to OpenBLAS |
| `G4-g331g-hse-<n>-<C\|D>` | HSE06 fixed work | C D D C C D | the same on HSE06 |
| `W-s221`, `W-s331`, `W-c14` | the PBE precursor | — | writes the wavefunction for that system's HSE06 runs. On R |
| `P-s221`, `P-c14` | the HSE06 probe | — | 1 SCF step and the forces, to time the case. On R |
| `P-s331` | the HSE06 probe | — | stopped 51 minutes in, before its first SCF step finished. It has no `LOOP+` |

## Reading a label

`<group>-<system>-<functional>-<n>-<build>`, for example `F1-g331g-hse-3-C`:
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
| `s331` | TiO2, the 3×3×1 supercell: 108 atoms, 2×2×4 k-points, `vasp_std` |
| `g331g` | the same cell and inputs, run with `vasp_gam` |
| `v331` | the 3×3×1 cell with one O vacancy: 107 atoms, Γ point, spin on, `vasp_gam` |
| `c14` | Co3O4, the 14-atom primitive cell, 4×4×4 k-points, spin on, `vasp_std` |

The index, [`../README.md`](../README.md), explains how the codes are formed and what
each case is.

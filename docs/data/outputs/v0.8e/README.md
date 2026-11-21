# v0.8e outputs

`OUTCAR` and `OSZICAR` of the 60 runs of block 1 of v0.8e's series (20–21 Nov 2026):
every system on the final configuration against the baseline. These are the runs the
v0.8 speedups come from. Results: [`docs/RESULTS-v0.8.md`](../../../RESULTS-v0.8.md) §2.5.
Extract: `docs/data/v0.8e-runs.tsv`.

## Builds

| Letter | Manifests (std, gam) | What it is |
| --- | --- | --- |
| A | `v06a-off`, `v08g-off` | the v0.5 OpenBLAS start: the interposer with everything off, on OpenBLAS and Homebrew's FFTW |
| B | `v08d1`, `v08d1g` | T, the final configuration of v0.8 (v0.8d) |

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `Se-<system>-pbe-<n>-<A\|B>` | PBE single point | A B B A A B | the series on PBE: three runs of each build, in one session |
| `Se-<system>-hse-<n>-<A\|B>` | HSE06 fixed work | A B B A A B | the series on HSE06: three runs of each build, in one session |

- **Pairs:** the speedup's spread comes from the adjacent pairs, runs 1 and 2, 4 and 3,
  5 and 6.
- **`Se`** is the series of v0.8e. v0.8a's first series used `S` ([`../v0.8a`](../v0.8a/README.md)).
- **Still to come:** `s221` (block 2), and the converged headline runs.

## Reading a label

`<group>-<system>-<functional>-<n>-<build>`, for example `Se-c14-hse-6-B`:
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
| `g331s` | TiO2, the 3×3×1 cell (108 atoms) at the Γ point, spin on, run with `vasp_std` |
| `g331g` | the same cell and inputs, run with `vasp_gam` |
| `v331` | the 3×3×1 cell with one O vacancy: 107 atoms, Γ point, spin on, `vasp_gam` |
| `c14` | Co3O4, the 14-atom primitive cell, 4×4×4 k-points, spin on, `vasp_std` |

The index, [`../README.md`](../README.md), explains how the codes are formed and what
each case is.

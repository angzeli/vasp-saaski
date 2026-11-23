# v0.8a outputs

`OUTCAR` and `OSZICAR` of v0.8a's 85 runs (17–18 Nov 2026). v0.8a ran the first material
series on the configuration v0.7 froze, found it slower than the baseline on the large
cells, and fixed that with a DGEMV route by stride. Results:
[`docs/RESULTS-v0.8.md`](../../../RESULTS-v0.8.md) §2.1. Extract: `docs/data/v0.8a-runs.tsv`.

## Builds

| Letter | Manifests (std, gam) | What it is |
| --- | --- | --- |
| A | `v06a-off`, `v08g-off` | the v0.5 OpenBLAS start: the interposer with everything off |
| B | `v07r`, `v08g-v07r` | the configuration v0.7 froze |
| P | `v08s1` | B′: B with DGEMV routed by stride (strided calls to Accelerate, unit-stride calls to OpenBLAS) |
| R | `v08s3` | B‴: B′, with unit-stride DGEMV on matrices of at most 1 MiB also sent to Accelerate. v0.8a's final configuration |
| — | `v08s2` | B″: B′ with DGEMM on OpenBLAS. Only its smoke run is here |

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `W-b12`, `W-g331s`, `W-g331g`, `W-v331` | the PBE precursor | — | writes the wavefunction that system's HSE06 runs restart from. On B |
| `R-v331` | `v331-relax` | — | the PBE+U relaxation of the vacancy cell (30 ionic steps), before `W-v331`. On B |
| `P-g331g` | the HSE06 probe | — | 1 SCF step and the forces, to time the case. On B |
| `S-<system>-<pbe\|hse>-<n>-<A\|B>` | PBE single point, HSE06 fixed work | A B B A A B | the first series: A against B on `b12`, `g331s`, `g331g` and `v331`, three runs of each |
| `smoke-v08s1-b12-pbe`, `smoke-v08s2-b12-pbe` | PBE single point | — | smoke tests of B′ and B″ |
| `G1-g331s-pbe-<n>-<A\|B\|P>` | PBE single point | A B P P B A A B P | gate G1: B′ no slower than A, and faster than B |
| `G2-b12-pbe-<n>-<B\|P>` | PBE single point | B P P B B P | gate G2: B′ against B. It failed, which led to B‴ |
| `G2b-b12-pbe-<n>-<B\|R>` | PBE single point | B R R B B R | gate G2 again, for B‴ |
| `G1s-g331s-pbe-1-P`, `G1s-g331s-pbe-2-R` | PBE single point | P R | a spot-check that B‴ keeps B′'s time on the large cell |
| `G3-b12-hse-<n>-<B\|R>` | HSE06 fixed work | B R R B B R | gate G3: B‴ no slower than B on HSE06 |

`R-v331` was launched twice under one label; the folder holds the second launch.

## Reading a label

`<group>-<system>-<functional>-<n>-<build>`, for example `S-g331s-hse-4-A`:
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

The index, [`../README.md`](../README.md), explains how the codes are formed and what
each case is.

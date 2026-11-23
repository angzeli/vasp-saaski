# v0.8e outputs

`OUTCAR` and `OSZICAR` of the 84 runs of v0.8e: the series' 72 runs in two blocks
(20–22 Nov 2026), every system on the final configuration against the baseline, and the
two reruns of `b12` PBE (22 Nov 2026). These are the runs the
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
| `Sr-b12-pbe-<n>-<A\|B>` | PBE single point | A B B A A B | the first rerun of `b12` PBE; iCloud sync disturbed its host |
| `Sr2-b12-pbe-<n>-<A\|B>` | PBE single point | A B B A A B | the second rerun of `b12` PBE, on a quiet host; its set is the `b12` PBE result |

- **Pairs:** the speedup's spread comes from the adjacent pairs, runs 1 and 2, 4 and 3,
  5 and 6.
- **`Se`** is the series of v0.8e. v0.8a's first series used `S` ([`../v0.8a`](../v0.8a/README.md)).
- **The series' own `b12` PBE set** (`Se-b12-pbe-*`) ran while the host was settling. It's
  kept and marked as disturbed in §2.5, beside both reruns.
- **Still to come, in v0.8g:** `s331`'s pair and the converged headline runs.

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
| `s221` | TiO2, the 2×2×1 cell (48 atoms), 3×3×4 k-points, `vasp_std` |

The index, [`../README.md`](../README.md), explains how the codes are formed and what
each case is.

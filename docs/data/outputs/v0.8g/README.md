# v0.8g outputs

`OUTCAR` and `OSZICAR` of the 21 runs of v0.8g that have finished, as of 28 Nov 2026: the
chain's 16 runs (23–28 Nov 2026), that is the two converged headliners and `s331`'s two
pairs, one untimed ScaLAPACK profile (23 Nov), and `s331`'s PBE positions 3–6 from after
the chain (28 Nov). The rest of the after-chain runs are added as they finish. Results:
[`docs/RESULTS-v0.8.md`](../../../RESULTS-v0.8.md) §2.7. Extracts:
`docs/data/v0.8g-converged.tsv` (the runs to EDIFF: times, steps, agreement),
`docs/data/v0.8g-fixed-work.tsv` (`s331`'s HSE06 pair) and `docs/data/v0.8g-energy.tsv`
(energy to solution).

## Builds

| Letter | Manifests (std, gam) | What it is |
| --- | --- | --- |
| A | `v06a-off`, `v08g-off` | the v0.5 OpenBLAS start: the interposer with everything off, on OpenBLAS and Homebrew's FFTW |
| B | `v08d1`, `v08d1g` | T, the final configuration of v0.8 (v0.8d) |
| T | `v08d1` | the same build as B, in a single untimed run |

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `Cv-<system>-<n>-<A\|B>` | HSE06 single point, run to convergence | A B B A A B | the converged headliners: time to solution, launch to exit |
| `Se-s331-pbe-<n>-<A\|B>` | PBE single point | A B B A A B | `s331`'s PBE set. The chain ran positions 1 and 2; positions 3 to 6 ran after it |
| `Se-s331-hse-<n>-<A\|B>` | HSE06 fixed work | A B | `s331`'s HSE06 pair: one run of each build, restarted from `W-s331` |
| `N-s331-pbe-T` | PBE single point | one run | the ScaLAPACK profile at 504 bands: untimed, with `sample` on two of the eight ranks |

- **Pairs:** the speedup's spread comes from the adjacent pairs, runs 1 and 2, 4 and 3,
  5 and 6.
- **`Cv-b12k884-5-A` and `-6-B`** ran under `powermetrics`. 5-A is flagged in §2.7, not
  dropped.
- **Still to come, after the chain:** the profiling pair `Pw-v331-1-A` and `-2-B`, which
  runs under `powermetrics` beside `Cv-v331`.

## Reading a label

`Cv-<system>-<n>-<build>`, for example `Cv-b12k884-4-A`:
- **`Cv`:** a converged run.
- **System:** one of the codes below.
- **`<n>`:** the run's position in the group's order, counted from 1.
- **Build:** one letter, as in the builds table.

`Se-` labels read as in [`../v0.8e`](../v0.8e/README.md). `N-` is a single run, not a
member of a rotation.

## Systems

| Code | System |
| --- | --- |
| `b12k884` | anatase TiO2, the 12-atom cell, at v0.4–v0.7's 8×8×4 k-points (case `b12-k884-hse-conv`), `vasp_std` |
| `v331` | the 3×3×1 cell with one O vacancy: 107 atoms, Γ point, spin on, `vasp_gam` |
| `s331` | TiO2, the 3×3×1 cell (108 atoms), 2×2×4 k-points, `vasp_std` |

The index, [`../README.md`](../README.md), explains how the codes are formed and what
each case is.

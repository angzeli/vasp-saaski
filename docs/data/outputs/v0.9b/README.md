# v0.9b outputs

`OUTCAR` and `OSZICAR` of the 96 runs of v0.9b on the Mac mini (M5 Pro), 23 Nov to 2 Dec 2026:
- the series' 72 runs;
- `s331`'s eight;
- the converged headliners' twelve;
- v0.9a's four untimed smoke runs.

Every choice in T was made on the M3 Max. Results: [`docs/RESULTS-v0.9.md`](../../../RESULTS-v0.9.md) §2. Extracts: `docs/data/v0.9b-runs.tsv` (the series and the smoke runs), `v0.9b-observables.tsv`, `v0.9b-summary.tsv`, `v0.9b-converged.tsv` (the runs to EDIFF) and `v0.9b-energy.tsv`.

## Builds

| Letter | Manifests (std, gam) | What it is |
| --- | --- | --- |
| A | `v09-off`, `v09g-off` | the v0.5 OpenBLAS start: the interposer with everything off, on OpenBLAS and Homebrew's FFTW |
| B, T | `v09-t`, `v09g-t` | T, the final configuration of v0.8, relinked on the Mac mini from the same 321 objects |

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `Se-<system>-pbe-<n>-<A\|B>` | PBE single point | A B B A A B | the series on PBE, and `s331`'s PBE set |
| `Se-<system>-hse-<n>-<A\|B>` | HSE06 fixed work | A B B A A B | the series on HSE06. `s331`'s is one pair, 1-A and 2-B |
| `Cv-<system>-<n>-<A\|B>` | HSE06 single point, run to convergence | A B B A A B | the converged headliners: time to solution, launch to exit |
| `X-<system>-pbe-<A\|T>` | PBE single point | one run each | v0.9a's smoke runs, untimed: their times are not measurements |

- **Pairs:** the speedup's spread comes from the adjacent pairs, runs 1 and 2, 4 and 3, 5 and 6.
- **Labels and systems** read as in [`../v0.8e`](../v0.8e/README.md) and [`../v0.8g`](../v0.8g/README.md).

The index, [`../README.md`](../README.md), explains how the codes are formed and what each case is.

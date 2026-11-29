# v0.6 outputs

`OUTCAR` and `OSZICAR` of v0.6's 56 runs (13–16 Nov 2026). v0.6 ran the first converged HSE06 pair and tested three more changes: VASP linked directly against Accelerate, a cache for FFTW plans, and an FFTW built with NEON. Results: [`docs/RESULTS-v0.6.md`](../../../RESULTS-v0.6.md). Extract: `docs/data/v0.6-runs.tsv`.

## Cases

`si2` (smoke test), and on anatase TiO2 (12 atoms, 8×8×4 k-points): `tio2-pbe-sp` (PBE single point), `tio2-hse06-fw` (HSE06 fixed work: 2 SCF steps and then the forces) and `tio2-hse06-sp` (HSE06 to convergence).

## Builds

| Manifest | Label word | What it is |
| --- | --- | --- |
| `v06a-off` | `off` | the interposer present with everything off: OpenBLAS and Homebrew's FFTW. The baseline of every later version |
| `v06a-accel` | `accel` | DGEMV and DGEMM routed to Accelerate by the interposer |
| `v06a-accel-cache` | `cache` | the same, with the FFTW plan cache on |
| `v06d-direct` | `direct` (D0) | VASP linked directly against Accelerate, no routing: the first such relink |
| `v06d-direct2` | `direct` (D1, P, M) | the direct relink the timed pairs use |
| `v06n-accel-neon` | `neon` | the Accelerate route, plan cache off, on an FFTW built with NEON |
| `v06n-accel-brew` | `brew` | the same, on Homebrew's FFTW (which has no SIMD on this hardware) |
| `v06r-neon`, `v06r-brew` | `rc-neon`, `rc-brew` | the release candidates: Accelerate route and plan cache both on, on the NEON and the Homebrew FFTW |

## Runs

| Label | Case | Builds compared | What it is for |
| --- | --- | --- | --- |
| `S1-si2-off`, `S2-si2-accel`, `S3-si2-accel-cache` | `si2` | — | smoke tests of the three `v06a` builds |
| `T1-hse-conv-off`, `T2-hse-conv-accel` | HSE06 to convergence | OpenBLAS, Accelerate route | the converged pair: time to solution |
| `C1` … `C6` | PBE single point | `accel` against `cache` | the plan cache, three pairs |
| `Q1` … `Q6` | PBE single point | `accel` against `cache` | the same three pairs again on a quiet host |
| `K1` … `K4` | HSE06 fixed work | `accel` against `cache` | the plan cache on HSE06, two pairs |
| `D0-si2-direct`, `D0-sp-direct` | `si2`, PBE single point | — | smoke tests of the first direct relink |
| `D1-si2-direct`, `D1-sp-direct` | `si2`, PBE single point | — | smoke tests of the second direct relink |
| `P1` … `P6` | PBE single point | `direct` against `accel` | the direct link, three pairs |
| `M1` … `M4` | HSE06 fixed work | `direct` against `accel` | the direct link on HSE06, two pairs |
| `N0-si2-neon`, `N0-sp-neon`, `N0-sp-brew` | `si2`, PBE single point | — | smoke tests of the two FFTW builds |
| `F1` … `F6` | PBE single point | `neon` against `brew` | the NEON FFTW, three pairs |
| `G1` … `G4` | HSE06 fixed work | `neon` against `brew` | the NEON FFTW on HSE06, two pairs |
| `R0a` … `R0d` | `si2`, PBE single point | — | smoke tests of the two release candidates |
| `R1` … `R4` | HSE06 fixed work | `rc-brew` against `rc-neon` | the release candidates, two pairs |

## Reading a label

`<series><number>-<case>-<build>`: the series letter and number are in the table; the number is the position within the series, and the last word says which of the two builds that run used. `sp` is the PBE single point, `hse-fw` HSE06 fixed work, `hse-conv` the converged HSE06 run.

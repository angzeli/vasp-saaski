# v0.7 outputs

`OUTCAR` and `OSZICAR` of v0.7's 35 runs (16–17 Nov 2026). v0.7 moved the FFTs to ArmPL and routed some ZGEMM shapes to Accelerate, then froze the configuration that v0.8 benchmarks. Results: [`docs/RESULTS-v0.7.md`](../../../RESULTS-v0.7.md). Extract: `docs/data/v0.7-runs.tsv`.

## Cases

`si2` (smoke test), and on anatase TiO2 (12 atoms, 8×8×4 k-points): `tio2-pbe-sp` (PBE single point), `tio2-hse06-fw` (HSE06 fixed work: 2 SCF steps and then the forces) and `tio2-hse06-sp` (HSE06 to convergence).

## Builds

| Manifest | Label word | What it is |
| --- | --- | --- |
| `v06r-neon` | `ref` | v0.6's release setup: the reference |
| `v07-armpl` | `armpl`, `off` | ArmPL's FFT behind an FFTW shim, the ZGEMM route off |
| `v07-armpl-zroute` | `route`, `cand`, `final` | the same with the ZGEMM shape route on: the final candidate |
| `v07r` | — | the release candidate built from the frozen configuration |
| `v06a-off` | `base` | the v0.5 OpenBLAS start: the interposer with everything off |
| `none` | `stock` | stock VASP, with no interposer |

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `S1-sp-armpl`, `S2-sp-armpl-zroute` | PBE single point | — | smoke tests of the two new builds |
| `D1-<n>-<ref\|armpl>` | PBE single point | ref, armpl, armpl, ref, ref, armpl | ArmPL's FFT against v0.6 |
| `D3-<n>-<off\|route>` | PBE single point | off, route, route, off, off, route | the ZGEMM shape route, on against off |
| `D2-<n>-<cand\|ref>` | HSE06 fixed work | cand, ref, ref, cand, cand, ref | the final candidate against v0.6: the headline factor |
| `E1-hse-conv` | HSE06 to convergence | — | the converged run of the frozen configuration. It was stopped after 7 SCF steps and deferred to v0.8, so it has no `LOOP+` |
| `E2-<n>-<base\|final>` | PBE single point | base, final, final, base, base, final | the v0.5 start against the frozen configuration, in one session |
| `E3-<n>-<stock\|base>` | PBE single point | stock, base, base, stock, stock, base | stock VASP against the interposer with everything off |
| `F0-si2`, `F0-pbe` | `si2`, PBE single point | — | smoke tests of the release candidate `v07r` |

## Reading a label

`<phase><gate>-<n>-<build word>`: `D` and `E` are the document's phases D (VASP pairs) and E (baselines), the digit is the gate, `<n>` is the run's position in the gate's order (1 to 6), and the last word is the build, as in the builds table. `E3-1-stock` was launched twice: the first launch was refused before VASP started and left no files.

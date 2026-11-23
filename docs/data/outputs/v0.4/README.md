# v0.4 outputs

`OUTCAR` and `OSZICAR` of v0.4's 20 runs (launched 10–11 Nov 2026). v0.4 asked whether the ZGEMM
calls of a real workload are large enough for the GPU, and what forcing them there
costs. Results: [`docs/RESULTS-v0.4.md`](../../../RESULTS-v0.4.md). Extract:
`docs/data/v0.4-runs.tsv`.

## Cases

All on anatase TiO2 (12 atoms, 8×8×4 k-points): `tio2-pbe` (variable-cell relaxation),
`tio2-pbe-sp` (single point on the relaxed cell) and `tio2-hse06-sp` (HSE06 single point).

## Builds

| Manifest | Mode | What it is |
| --- | --- | --- |
| `v04-off` | `off` | the backend sees every ZGEMM call and passes it to OpenBLAS on the CPU |
| `v04-force` | `force` | every ZGEMM call is forced onto the GPU, with no check |
| `v04-force-check` | `force-check` | forced onto the GPU, and each result checked against a CPU shadow |

## Runs

| Label | Case | Build | What it is for |
| --- | --- | --- | --- |
| `A1-tio2-r4-nc1`, `A2-tio2-r8-nc1`, `A3-tio2-r8-nc4` | relaxation | off | the shape census, at three run settings |
| `P1-tio2-r8-off-profile` | relaxation | off | the profiled run (sampler dumps) |
| `A6-tio2-r8-nc1-force-check` | relaxation | force-check | correctness of the GPU results |
| `T1-…`, `T2-…`, `T3-…` (`off` and `force` of each) | relaxation | off, force | three timing pairs, in the order off, force, force, off, off, force |
| `S1a-sp-r8-nc1`, `S1b-…`, `S1c-…` | PBE single point | off | the census, three repeats |
| `S2-sp-r8-off-profile` | PBE single point | off | the profiled run |
| `S3-sp-r8-nc1-force-check` | PBE single point | force-check | correctness |
| `S4-off-sp-r8`, `S4-force-sp-r8` | PBE single point | off, force | one timing pair |
| `H1-hse-r8-nc1` | HSE06 single point | off | the first launch, stopped after two SCF steps to lift its 12 h limit |
| `H1b-hse-r8-nc1` | HSE06 single point | off | the continuation from that run's wavefunction, to convergence. This is the run the document calls H1 |

## Reading a label

`<series><number>-<case>-<settings>`:
- **Series:** `A` census of the relaxation, `S` single point, `H` HSE06, `T` timing pair,
  `P` profiled.
- **`tio2`, `sp`, `hse`:** the relaxation, the PBE single point, the HSE06 single point.
- **`r4`, `r8`:** 4 or 8 MPI ranks. **`nc1`, `nc4`:** NCORE 1 or 4.
- **`off`, `force`, `force-check`:** the backend's mode, as in the builds table.

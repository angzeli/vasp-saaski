# v0.5 outputs

`OUTCAR` and `OSZICAR` of v0.5's 25 runs (12–13 Nov 2026). v0.5 measured where the time
goes with timers on every BLAS and FFT call, and then moved DGEMV and DGEMM to
Accelerate. Results: [`docs/RESULTS-v0.5.md`](../../../RESULTS-v0.5.md). Extract:
`docs/data/v0.5-runs.tsv`.

## Cases

`si2` (smoke test), and on anatase TiO2 (12 atoms, 8×8×4 k-points): `tio2-pbe-sp` (PBE
single point), `tio2-pbe` (PBE relaxation) and `tio2-hse06-fw` (HSE06 fixed work: 2 SCF
steps and then the forces).

## Builds

Every build is the same VASP objects relinked; within a family the builds differ in one
default only.

| Manifest | What it is |
| --- | --- |
| `v05b-off`, `v05-off` | the profiling family with profiling off: OpenBLAS, nothing timed |
| `v05b-profile`, `v05-profile` | the same, with a timer on every DGEMV, DGEMM and FFTW call |
| `v05b-reuse` | the same, also counting how often a DGEMV call reuses the previous call's matrix |
| `v05f-off` | the BLAS A/B family, with DGEMV and DGEMM on OpenBLAS |
| `v05f-accel` | the same, with DGEMV and DGEMM on Accelerate |

The document's table of binaries lists the `v05b` and `v05f` families. It doesn't say
how the `v05-` builds, used by the first runs, differ from `v05b-`.

## Runs

| Label | Case | Build | What it is for |
| --- | --- | --- | --- |
| `Si-off`, `Si-profile` | `si2` | off, profile | smoke tests of the profiling builds |
| `A1-sp-profile`, `A2-…`, `A3-…` | PBE single point | profile | the profiled runs, alternated with A4–A6 |
| `A4-sp-off`, `A5-…`, `A6-…` | PBE single point | off | their unprofiled partners |
| `A7-sp-reuse` | PBE single point | reuse | the matrix-reuse probe |
| `A8-relax-profile` | PBE relaxation | profile | the profiled relaxation (11 ionic steps) |
| `A9-sp-profile-sampled` | PBE single point | profile | profiled, with sampler dumps taken |
| `H1-hse-fw-profile` | HSE06 fixed work | profile | the HSE06 census (`docs/data/v0.5-census.tsv`), with sampler dumps |
| `H2-hse-fw-off` | HSE06 fixed work | off | its unprofiled partner |
| `S1-si-v05f-off`, `S2-si-v05f-accel` | `si2` | `v05f` off, accel | smoke tests of the BLAS A/B builds |
| `H7-hse-fw-v05f-off`, `H8-hse-fw-v05f-accel` | HSE06 fixed work | OpenBLAS, Accelerate | the first HSE06 pair, OpenBLAS first |
| `H9-hse-fw-v05f-accel`, `H10-hse-fw-v05f-off` | HSE06 fixed work | Accelerate, OpenBLAS | the second pair, Accelerate first |
| `P1-sp-v05f-off` … `P6-sp-v05f-accel` | PBE single point | OpenBLAS, Accelerate | three pairs, in the order off, accel, accel, off, off, accel |

## Reading a label

`<series><number>-<case>-<build>`:
- **Series:** `A` the profiling phase, `H` HSE06, `P` the PBE pairs, `S` and `Si` smoke
  tests. Numbers are the launch order within the series. H3 to H6 aren't in the launch ledgers.
- **`sp`, `relax`, `hse-fw`, `si`:** the PBE single point, the relaxation, HSE06 fixed
  work, the silicon smoke test.
- **`off`, `profile`, `reuse`, `accel`:** the build, as in the table above.

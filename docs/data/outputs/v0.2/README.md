# v0.2 outputs

`OUTCAR` and `OSZICAR` of v0.2's two runs (2 Nov 2026). v0.2 fixed a defect in v0.1 that
could return a wrong result silently, added modes and telemetry, and benchmarked the GPU
against the CPU shape by shape. Results: [`docs/RESULTS-v0.2.md`](../../../RESULTS-v0.2.md).
Extract: `docs/data/v0.2-runs.tsv`.

## Case

`si2`: the same 2-atom silicon static PBE inputs as v0.1 (ENCUT 300, a 2×2×2 Γ-centred
mesh, EDIFF 1e-6), on one MPI rank.

## Runs

| Label | Backend mode | What it is |
| --- | --- | --- |
| `si2-v0.2-off` | `off` | every ZGEMM call stays on the CPU (OpenBLAS): the reference |
| `si2-v0.2-force` | `force`, with the shadow check and telemetry | every ZGEMM call goes to the GPU, each result is checked against a CPU shadow, and each call's shape is recorded |

## Reading a label

`si2` is the case, `v0.2` the version (to tell these runs from v0.1's), and `off` or
`force` the backend's mode. `force` sends every call to the GPU whatever its size; it
replaced v0.1's `on`.

## Notes

- **A correctness result, not a timing:** as in v0.1, the forced run includes the shadow
  check.
- **The shapes recorded in `si2-v0.2-force`** are in `docs/data/v0.2-zgemm-shapes.tsv`.
- **The benchmark of v0.2** ran without VASP, so it has no files here. It is in
  `docs/data/v0.2-bench-summary.tsv` and `v0.2-bench-raw.tsv`.

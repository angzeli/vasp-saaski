# v0.1 outputs

`OUTCAR` and `OSZICAR` of v0.1's two runs (2 Nov 2026). v0.1 was the first Metal ZGEMM
backend: it asked whether VASP reaches the same result when every complex matrix product
is computed on the GPU. Results: [`docs/RESULTS-v0.1.md`](../../../RESULTS-v0.1.md).
Extract: `docs/data/v0.1-runs.tsv`.

## Case

`si2`: 2-atom silicon, static PBE (ENCUT 300, a 2×2×2 Γ-centred mesh, EDIFF 1e-6), on one
MPI rank. Both runs used the same relinked binary and identical inputs.

## Runs

| Label | Backend | What it is |
| --- | --- | --- |
| `si2-off` | off | every ZGEMM call stays on the CPU (OpenBLAS): the reference |
| `si2-on` | on, with the shadow check | every ZGEMM call goes to the GPU, and each result is checked against a CPU shadow |

## Reading a label

`si2` is the case; `off` and `on` are the backend's state. v0.1 had only these two.

## Notes

- **These runs are a correctness result, not a timing.** The `on` run includes the
  shadow check, and each GPU call carries overhead far larger than the work at these
  sizes. The document makes no speed claim.
- **The backend's counters** (802 calls, all consumed on the GPU in `si2-on`, no check
  failure) aren't in these two files. They are in the extract.

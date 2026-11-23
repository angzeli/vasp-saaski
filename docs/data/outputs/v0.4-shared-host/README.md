# v0.4 shared-host outputs

`OUTCAR` and `OSZICAR` of v0.4's first session (10 Nov 2026), which ran on a host shared
with another workload. [`docs/RESULTS-v0.4.md`](../../../RESULTS-v0.4.md) says these runs
are superseded and doesn't use them: the labels `A1` to `A3` and `A6` were run again on
an idle host, and those reruns are in [`../v0.4`](../v0.4/README.md). They are kept
here for completeness. Extract: `docs/data/v0.4-shared-host-runs.tsv`.

| Label | Case | Build | What it was |
| --- | --- | --- | --- |
| `A1-tio2-r4-nc1`, `A2-tio2-r8-nc1`, `A3-tio2-r8-nc4` | `tio2-pbe` (relaxation) | off | the shape census, at three run settings |
| `A5-co3o4-r8-nc1` | `co3o4-pbe` | off | the census on Co3O4's 56-atom conventional cell. It was not run again in v0.4 |
| `A6-tio2-r8-nc1-force-check` | `tio2-pbe` | force-check | the GPU correctness run; it was stopped before it finished |

- **Builds:** the manifests are named `vmb-v040-off` and `vmb-v040-force-check` here.
  They are the `off` and `force-check` modes described in [`../v0.4`](../v0.4/README.md).
- **Labels** read as in v0.4: `r4`/`r8` are MPI ranks, `nc1`/`nc4` are NCORE.
- **`A6` has a `LOOP+`** for the ionic steps it completed, although the run was stopped.

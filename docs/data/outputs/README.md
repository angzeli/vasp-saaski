# docs/data/outputs

The primary files behind the timings in `docs/data`: what VASP and the runner wrote for
each run, kept so that a figure in an extract can be checked against its source (#54).

`<stage>/<label>/` holds three files of the run with that label:

| File | Written by | What it is the source of |
| --- | --- | --- |
| `OUTCAR` | VASP | `LOOP+`, the time of each SCF step and of the forces, the step count, energies, forces. It also records every input parameter, the structure, the k-points and the potentials' names |
| `OSZICAR` | VASP | the energy at each SCF step |
| `RUN_METADATA.txt` | the runner | the whole-job time (`elapsed_s`), the binary and its digest, the manifest, the run's settings and how it ended |

- **`OUTCAR` and `OSZICAR` are byte-for-byte copies.**
- **`RUN_METADATA.txt` has one change:** the home directory in its paths is written as `~`.
- **Checked when copied:** each `OUTCAR`'s last `LOOP+` and each record's `elapsed_s` equal
  the run's row in `docs/data/<stage>-runs.tsv`.

## What is here

| Stage | Runs | Extract |
| --- | --- | --- |
| `v0.8e` | the 60 runs of the series' block 1 | `docs/data/v0.8e-runs.tsv` |

## What is not here

- **`POTCAR`:** not redistributed, under the VASP licence. Each `OUTCAR` names the
  potentials used.
- **`WAVECAR`, `CHGCAR`, `vasprun.xml`, `PROCAR`, `DOSCAR`:** too large for a repository
  (`vasprun.xml` alone is about 10 MiB per run).
- **The runs of v0.4–v0.8d:** development history. Their extracts are in `docs/data`.

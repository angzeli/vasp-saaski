# docs/data/outputs

The primary files behind the timings in `docs/data`: what VASP itself wrote for each run, kept so that a figure in an extract can be checked against its source (#54).

## Layout

```
docs/data/outputs/<patch>/README.md         what the patch's runs are, and what every code in a label means
docs/data/outputs/<patch>/<label>/OUTCAR    VASP's main output of the run with that label
docs/data/outputs/<patch>/<label>/OSZICAR   VASP's per-step summary of the same run
```

A patch is a version (`v0.1` to `v0.7`) or a stage of v0.8 (`v0.8a` to `v0.8g`) or v0.9 (`v0.9b`, `v0.9c`). A label is the run's name in the `RESULTS` documents and in the `label` column of the patch's extract, `docs/data/<patch>-runs.tsv`. Folder names sort by label, so the runs of one group sit together.

| File | What it is the source of |
| --- | --- |
| `OUTCAR` | `LOOP+` (the timed measure of a fixed-work run), the time of each SCF step and of the forces, the step count, energies and forces. It also records every input parameter, the structure, the k-points and the names of the potentials |
| `OSZICAR` | the energy at each SCF step |

- **Both are byte-for-byte copies.** Nothing in them was edited.
- **Checked when copied:** each `OUTCAR`'s last `LOOP+` equals `loop_plus_s` in the run's row of the extract. A stopped run has no `LOOP+`, and its row has none.

## Patches

| Patch | Runs | What it measured | Results |
| --- | --- | --- | --- |
| [`v0.1`](v0.1/README.md) | 2 | whether VASP gives the same result with ZGEMM on the GPU | `docs/RESULTS-v0.1.md` |
| [`v0.2`](v0.2/README.md) | 2 | the same after the safety fix, with the call shapes recorded | `docs/RESULTS-v0.2.md` |
| [`v0.4`](v0.4/README.md) | 20 | where ZGEMM calls land on a real workload, and the cost of forcing them onto the GPU | `docs/RESULTS-v0.4.md` |
| [`v0.4-shared-host`](v0.4-shared-host/README.md) | 5 | v0.4's first session, on a shared host; superseded | not used in the results |
| [`v0.5`](v0.5/README.md) | 25 | where the time goes, and DGEMV/DGEMM on Accelerate | `docs/RESULTS-v0.5.md` |
| [`v0.6`](v0.6/README.md) | 56 | the converged HSE06 pair, a direct link, the FFTW plan cache and a NEON FFTW | `docs/RESULTS-v0.6.md` |
| [`v0.7`](v0.7/README.md) | 35 | ArmPL's FFT and the ZGEMM shape route; the frozen configuration | `docs/RESULTS-v0.7.md` |
| [`v0.8a`](v0.8a/README.md) | 85 | the first material series, and the DGEMV stride route | `docs/RESULTS-v0.8.md` §2.1 |
| [`v0.8b`](v0.8b/README.md) | 51 | `vasp_gam`'s FFT plans cached; probes of the larger cells | `docs/RESULTS-v0.8.md` §2.2 |
| [`v0.8c`](v0.8c/README.md) | 47 | the FFT library chosen per transform kind and grid | `docs/RESULTS-v0.8.md` §2.3 |
| [`v0.8d`](v0.8d/README.md) | 38 | a fast path for the tiny DGEMV calls | `docs/RESULTS-v0.8.md` §2.4 |
| [`v0.8e`](v0.8e/README.md) | 84 | the series on the final configuration (both blocks), and the two reruns of `b12` PBE | `docs/RESULTS-v0.8.md` §2.5 |
| [`v0.8f`](v0.8f/README.md) | 62 | the GPU route on the 48- and 108-atom cells, the layout at NCORE 4, r2SCAN, the attribution ladder, and profiles | `docs/RESULTS-v0.8.md` §2.6 |
| [`v0.8g`](v0.8g/README.md) | 23 | the converged headliners, `s331`'s PBE set and HSE06 pair, a ScaLAPACK profile, and a profiling pair under `powermetrics` | `docs/RESULTS-v0.8.md` §2.7 |
| [`v0.9b`](v0.9b/README.md) | 96 | on the Mac mini (M5 Pro): the series, `s331` and the converged headliners on T, every choice made on the M3 Max | `docs/RESULTS-v0.9.md` §2 |
| [`v0.9c`](v0.9c/README.md) | 74 | U against T, U's choices derived per host: on the Mac mini (with the census) and on the MacBook | `docs/RESULTS-v0.9.md` §3 |

Each patch's README explains its own labels. Three things are common to all of them.

## Cases: what was calculated

A case is a set of inputs. Its name is in the `case` column of the extract.

| Case | What it is |
| --- | --- |
| `si2` | 2-atom silicon, static PBE. In v0.1 to v0.3 it is the case the GPU results were verified on; from v0.5 on it is a one-rank smoke test that a new binary runs and declares its libraries |
| `tio2-pbe` | anatase TiO2, 12 atoms (Ti4O8), 8×8×4 k-points: a PBE variable-cell relaxation (11 ionic steps) |
| `tio2-pbe-sp` | the same cell, relaxed: a PBE single point |
| `tio2-hse06-sp` | the same cell: an HSE06 single point, run to convergence |
| `tio2-hse06-fw` | the same cell: HSE06 "fixed work", exactly 2 SCF steps and then the forces, restarted from a stored wavefunction |
| `co3o4-pbe` | Co3O4, the 56-atom conventional cell: PBE |
| `<system>-…-pbe-wave` | v0.8: the PBE run that writes the wavefunction the HSE06 runs of that system restart from (the precursor) |
| `<system>-…-pbe-sp` | v0.8: a PBE single point |
| `<system>-…-hse-fw` | v0.8: HSE06 fixed work, 2 SCF steps and then the forces, restarted from the precursor |
| `<system>-…-r2scan-sp` | v0.8f: the system's PBE single point with r2SCAN in place of PBE (`METAGGA = R2SCAN`) |
| `<system>-…-hse-conv` | v0.8g: an HSE06 single point run to convergence (EDIFF), restarted from the precursor and timed launch to exit: the headline time to solution |
| `<system>-…-hse-probe` | v0.8: HSE06 with 1 SCF step and then the forces, to time a case before committing to it |
| `v331-relax`, `v331-pbeu-wave` | v0.8: the PBE+U relaxation of the vacancy cell, and the PBE+U single point that writes its wavefunction |

In v0.8 case names, `k664`, `k334`, `k224` and `k444` are the k-point mesh (6×6×4 and so on). `k884` is v0.4–v0.7's 8×8×4 mesh, which `b12`'s converged runs use. The Γ-point cases have none.

## Systems of v0.8

| Code | Reads as | System |
| --- | --- | --- |
| `b12` | **b**ulk, **12** atoms | anatase TiO2, the 12-atom cell, 6×6×4 k-points, `vasp_std`, no spin |
| `s221` | **s**upercell, **2×2×1** | 2×2×1 repetition of that cell: 48 atoms, 3×3×4 k-points, `vasp_std`, no spin |
| `s331` | **s**upercell, **3×3×1** | 3×3×1 repetition: 108 atoms, 2×2×4 k-points, `vasp_std`, no spin |
| `g331s` | **Γ** point, **3×3×1**, **s**td | the 108-atom cell at the Γ point only, spin on, run with `vasp_std` |
| `g331g` | **Γ** point, **3×3×1**, **g**am | the same cell and inputs, run with `vasp_gam` (the Γ-only binary, real arithmetic) |
| `v331` | **v**acancy, **3×3×1** | the 108-atom cell with one O removed: 107 atoms, Γ point, spin on, `vasp_gam` |
| `c14` | **C**o3O4, **14** atoms | Co3O4, the 14-atom primitive cell, 4×4×4 k-points, spin on (antiferromagnetic), `vasp_std` |

The three meshes of `b12`, `s221` and `s331` are the same sampling folded into larger cells, so their PBE energies per atom must agree. `g331s` and `g331g` share the cases named `g331-…`: the same physics through two code paths.

## Builds

A run's build is in the `manifest` column of the extract: the name of the reviewed binary manifest the launcher was given. Each patch's README says what its manifests are. Two recur as baselines:

- **`v06a-off`** (`vasp_std`) and **`v08g-off`** (`vasp_gam`): VASP relinked with the interposer present and everything in it off, on OpenBLAS and Homebrew's FFTW. This is "the v0.5 OpenBLAS start", condition A of v0.7 and v0.8.
- **`none`:** stock VASP, with no interposer.

## What is not here

- **`POTCAR`:** not redistributed, under the VASP licence. Each `OUTCAR` names the potentials used and echoes their header parameters.
- **`WAVECAR`, `CHGCAR`, `vasprun.xml`, `PROCAR`, `DOSCAR`:** too large for a repository (`vasprun.xml` alone is about 10 MiB per run of the larger cells).
- **The runner's records and the backend's reports:** they carry process ids, the host name and paths. What they record is in the extracts (`-runs.tsv`, `-rank-reports.tsv`).
- **Launches that left no run directory.** They are listed in the extracts as `no record`.
- **v0.3:** its two runs were made on the Mac mini, and only their evidence was archived, not their output files. Their figures are in `docs/data/v0.3-runs.tsv`.

`.gitignore` excludes VASP outputs everywhere in the repository. The two file kinds here are let through by an exception scoped to `docs/data/outputs/`.

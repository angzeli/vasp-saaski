# v0.8f outputs

`OUTCAR` and `OSZICAR` of the 62 runs of v0.8f: the chain's 55 runs (22–23 Nov 2026) and
seven untimed profiles. The chain tested the GPU route on the 48- and 108-atom cells, the
layout at NCORE 4, r2SCAN, and the attribution ladder from A to T. Six of the profiles ran
after the chain; the seventh, `N-g331g-hse-T`, ran on 20 Nov 2026 in v0.8e's step 0, and
its files are here because v0.8f's profile table uses it. Results:
[`docs/RESULTS-v0.8.md`](../../../RESULTS-v0.8.md) §2.6. Extract: `docs/data/v0.8f-runs.tsv`.

## Builds

| Letter | Manifests (std, gam) | What it is |
| --- | --- | --- |
| A | `v06a-off`, `v08g-off` | the v0.5 OpenBLAS start: the interposer with everything off, on OpenBLAS and Homebrew's FFTW |
| B | `v08d1`, `v08d1g` | T, the final configuration of v0.8 (v0.8d) |
| O, F, R | `v08f1-off`, `v08f1-force`, `v08f1-auto` | build G (`vasp_std` only): T plus v0.4's GPU region, with the GPU off, forced, and in auto mode (the region only) |
| C | `v08f1-check` | build G, forced, with the shadow check on every call |
| T (profiled) | `v08f1sp`, `v08d1gp` | T's configuration with the profiler on. `v08f1sp` is built from commit `666f1ed`'s sources (T plus the empty GPU region), so its runs are labelled `Tf` |

The ladder's six builds are named in the runs table.

## Runs

| Label | Case | Order | What it is for |
| --- | --- | --- | --- |
| `Pm-<system>` | r2SCAN single point | one run each | the probes: one B run per system, untimed; they set the serving rule and the budget |
| `Fl-b12-pbe-<n>-<A\|B>` | PBE single point | A B B A A B | the layout at NCORE 4 |
| `Fl-<system>-hse-<n>-<A\|B>` | HSE06 fixed work | A B | the layout at NCORE 4, one run of each build |
| `Fm-<system>-r2scan-<n>-<A\|B>` | r2SCAN single point | A B B A A B | r2SCAN |
| `Fd-c14-hse-<rung>` | HSE06 fixed work | rungs 1 to 6 | the attribution ladder: `v06a-off` (A), `v06a-accel-cache`, `v07r`, `v08s3`, `v08c1`, `v08d1` (T) |
| `Fc-<system>-pbe-check` | PBE single point | one run each | build C, untimed: every GPU result checked against the CPU |
| `Fu-s221-pbe-<n>-<O\|F>` | PBE single point | O F F O O F | the GPU on the 48-atom cell |
| `Fu-g331s-pbe-<n>-<O\|F\|R>` | PBE single point | O F R R F O O F R | the GPU on the 108-atom cell |
| `N-<system>-<functional>-T`, `-Tf` | as the functional | single runs | profiles, untimed |

- **NCORE:** the `Fl-` runs are at NCORE 4, every other run at NCORE 1 (the extract's
  `ncore` column). All use 8 ranks and KPAR 1.
- **`r2scan`** is the system's PBE single point with `METAGGA = R2SCAN` in place of
  `GGA = PE`.
- **Labels** read as v0.8e's ([`../v0.8e`](../v0.8e/README.md)):
  `<group>-<system>-<functional>-<n>-<build>`. A ladder label ends in its rung instead.

The systems are v0.8e's: `b12`, `s221`, `g331s`, `g331g` and `c14`. The index,
[`../README.md`](../README.md), explains the codes and the cases.

#!/usr/bin/env python3
"""Run N replicas of a replay benchmark together, behind the memory gate (v0.7).

    run_replicas.py --output NEW_DIR [--concurrency N] [--total-seconds T] -- COMMAND...

COMMAND is a benchmark that accepts --start-at UNIX (build/gpu_latency,
build/fftw_replay); the literal {out} in it is replaced by each replica's own
output file, NEW_DIR/proc-NN/out.tsv. Every replica gets one CPU thread, its
own process group and the same start time, so N replicas model N MPI ranks
sharing one GPU (Gates L and F, docs/RESULTS-v0.7.md). Host state and the
quiet/exploratory class are recorded as by scripts/run_bench.py, whose rules
this reuses.
"""
import argparse
import importlib.util
import os
import signal
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('run_bench', HERE / 'run_bench.py')
run_bench = importlib.util.module_from_spec(spec)
spec.loader.exec_module(run_bench)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--output', required=True, type=Path, help='new directory')
    parser.add_argument('--concurrency', type=int, default=1, help='replicas started together (1-8)')
    parser.add_argument('--total-seconds', type=float, default=900.0)
    parser.add_argument('--allow-warn-pressure', action='store_true',
                        help='explicit override: also run at WARN (level 2) pressure')
    parser.add_argument('command', nargs=argparse.REMAINDER, help='-- COMMAND with {out}')
    args = parser.parse_args()
    command = args.command[1:] if args.command[:1] == ['--'] else args.command
    if not 1 <= args.concurrency <= 8:
        parser.error('--concurrency must be 1..8')
    if not command or not any('{out}' in part for part in command):
        parser.error('COMMAND must contain {out}')

    before = run_bench.host_state()
    allowed = (1, 2) if args.allow_warn_pressure else (1,)
    ok = before['pressure_level'] in allowed and before['free_percent'] >= run_bench.MIN_FREE_PERCENT
    print(f'memory gate: pressure_level={before["pressure_level"]} '
          f'free={before["free_percent"]}% -> {"PASS" if ok else "FAIL"}')
    if not ok:
        raise SystemExit('insufficient memory headroom; not running')

    args.output.mkdir()  # parent must exist; refuses an existing directory
    env = {k: v for k, v in os.environ.items() if not k.startswith(('DYLD_', 'VMB_'))}
    env.update(OMP_NUM_THREADS='1', OPENBLAS_NUM_THREADS='1', VECLIB_MAXIMUM_THREADS='1')
    n = args.concurrency
    start_at = time.time() + 5.0 + n  # time for every replica to initialise Metal first
    commands = []
    for i in range(n):
        where = args.output / f'proc-{i:02d}'
        where.mkdir()
        commands.append([part.replace('{out}', str(where / 'out.tsv')) for part in command]
                        + ['--start-at', f'{start_at:.3f}'])
    limit = args.total_seconds + 5.0 + n
    started = time.monotonic()
    reason = 'completed'
    processes, logs = [], []
    try:
        for i, argv in enumerate(commands):
            log = (args.output / f'proc-{i:02d}' / 'stderr.log').open('w')
            logs.append(log)
            processes.append(subprocess.Popen(argv, env=env, stdout=log, stderr=subprocess.STDOUT,
                                              start_new_session=True))
        status = max(p.wait(timeout=max(1.0, limit - (time.monotonic() - started)))
                     for p in processes)
    except (subprocess.TimeoutExpired, KeyboardInterrupt) as stop:
        reason = 'timeout' if isinstance(stop, subprocess.TimeoutExpired) else 'interrupted'
        for process in processes:
            for sig in (signal.SIGTERM, signal.SIGKILL):
                try:
                    os.killpg(process.pid, sig)  # our own new process groups only
                    process.wait(timeout=10)
                    break
                except ProcessLookupError:
                    break
                except subprocess.TimeoutExpired:
                    continue
        status = 124
    finally:
        for log in logs:
            log.close()
    wall = time.monotonic() - started
    after = run_bench.host_state()
    busy = (before['pressure_level'] != 1 or before['load1'] > run_bench.BUSY_LOAD
            or before['busy_processes'] > 0 or after['pressure_level'] != 1
            or after['load1'] > run_bench.BUSY_LOAD + n or after['busy_processes'] > 0)
    lines = [f'exit={status}', f'reason={reason}', f'wall_seconds={wall:.3f}',
             f'timing_class={"exploratory" if busy else "quiet"}',
             f'allow_warn_pressure={int(args.allow_warn_pressure)}', f'concurrency={n}']
    lines += [f'before.{k}={v}' for k, v in before.items()]
    lines += [f'after.{k}={v}' for k, v in after.items()]
    lines.append('command=' + ' '.join(command))
    (args.output / 'host-state.txt').write_text('\n'.join(lines) + '\n')
    print('\n'.join(lines))
    return 0 if status == 0 else 1


if __name__ == '__main__':
    sys.exit(main())

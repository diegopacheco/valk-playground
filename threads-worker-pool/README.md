# Thread worker pool

Counts the prime numbers below 200000 with 1, 2, 4 and 8 operating system threads. The answer is always the same.

## How it works

1. `count_primes` starts the workers with `thread.start`.
2. It sends the start of each 5000 number chunk to a `Channel[uint]`, then closes the channel.
3. Each worker takes chunks until the channel is empty.
4. Results are added to a `Lock[Tally]` inside a `lock` block.
5. The main thread waits for every worker and reads the totals.

## Architecture

![Architecture](architecture.svg)

## Features

- Real parallel work: threads use more than one CPU core.
- Safe sharing: `Lock` data can only be reached inside a `lock` block.
- Fair load: a free worker takes the next chunk, so no worker sits idle early.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.thread`: starts the threads.
- `valk.sync`: gives the channel.

## Design decisions

- A chunk is counted first and the lock is taken after, so the lock is held for a very short time.
- 0 workers is an error. Without the check nobody would read the jobs.

## Files

| File | What it has |
|---|---|
| `src/main.valk` | entry point |
| `src/worker_pool.valk` | the logic |
| `tests/worker_pool_test.valk` | 4 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
```

Output:

```text
1 workers: 17984 primes below 200000 from 40 chunks
2 workers: 17984 primes below 200000 from 40 chunks
4 workers: 17984 primes below 200000 from 40 chunks
8 workers: 17984 primes below 200000 from 40 chunks
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 4 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

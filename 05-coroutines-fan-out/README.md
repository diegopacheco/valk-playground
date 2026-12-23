# Coroutine fan out

Calls 4 slow services at the same time on one thread, then compares the time with calling them one by one. The latency is simulated with a sleep.

## How it works

1. `co call_or_report(service)` starts a coroutine and returns a task.
2. `time.sleep_ms` pauses only that coroutine, so all of them wait together.
3. `await` collects the results in request order.
4. `sum_from_channel` runs a producer and a consumer over a channel that holds 2 values.

## Architecture

![Architecture](architecture.svg)

## Features

- Concurrency on one thread: the total time is close to the slowest call.
- Error isolation: a service that is down does not lose the other answers.
- Bounded channel: a fast producer waits for the consumer.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.sync`: gives `Channel`.
- `valk.time`: gives the sleep and a clock that never goes back.

## Design decisions

- The output prints `true` or `false` for the speed check and not the milliseconds, so it can be compared with `expected.txt`.
- The timing test allows up to 500 ms for a 100 ms wait, because a busy machine is slower. One by one would take 1000 ms.

## Files

| File | What it has |
|---|---|
| `src/fan_out.valk` | the logic |
| `src/main.valk` | entry point |
| `tests/fan_out_test.valk` | 4 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
```

Output:

```text
users ok
orders ok
billing down
search ok
concurrent run is at least twice as fast: true
sum of 1 to 100 through a channel: 5050
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 4 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

<img src="logo.svg" alt="valk playground" width="360">

# valk-playground

13 small pocs written in [Valk](https://valk-lang.dev/), a compiled language with static types, garbage collection and coroutines. Each poc has its own folder, README, `run.sh` and tests, and shows one part of the language. No poc uses an external package.

## Pocs

| Poc | What it shows | Unit tests |
|---|---|---|
| [interfaces-shapes](interfaces-shapes/README.md) | Different shapes behind one interface | 5 |
| [error-unions-config](error-unions-config/README.md) | Parses `key = value` text into a typed config | 5 |
| [generics-lru-cache](generics-lru-cache/README.md) | A cache with a fixed size for any key and value type | 5 |
| [closures-order-pipeline](closures-order-pipeline/README.md) | Turns a list of orders into revenue, totals per category and top customers, then prices an order through a list of discounts | 6 |
| [coroutines-fan-out](coroutines-fan-out/README.md) | Calls 4 slow services at the same time on one thread, then compares the time with calling them one by one | 4 |
| [threads-worker-pool](threads-worker-pool/README.md) | Counts the prime numbers below 200000 with 1, 2, 4 and 8 operating system threads | 4 |
| [json-document-store](json-document-store/README.md) | A small user database saved in one JSON file | 5 |
| [http-todo-api](http-todo-api/README.md) | A REST API for todos served by several worker threads | 5 |
| [tcp-key-value-store](tcp-key-value-store/README.md) | A small in memory key value server with a text protocol over TCP | 6 |
| [regex-log-analyzer](regex-log-analyzer/README.md) | Reads a web server access log and prints the requests, bytes, server errors, status codes and top paths | 6 |
| [crypto-hash-chain](crypto-hash-chain/README.md) | A small blockchain | 6 |
| [game-of-life](game-of-life/README.md) | The rules of Conway on a grid where the edges connect | 5 |
| [dijkstra-routes](dijkstra-routes/README.md) | Finds the shortest road between cities and says when there is no road or no such city | 6 |

Total: 68 unit tests, plus one end to end verification per poc.

## How it works

1. Each poc has its logic in `src/` and its unit tests in `tests/`. Both are compiled together by `valk test ./src ./tests`.
2. `run.sh` builds `build/app` and runs it.
3. `test.sh` runs the lint, the format check and the unit tests, then verifies the real program.
4. For 11 pocs the output of `run.sh` must match `expected.txt`.
5. For the 2 servers, `verify.sh` starts the server on a test port, sends real requests and stops it.

## Architecture

![Architecture](architecture.svg)

## Features

- One folder per poc: each one can be read and run alone.
- Checks that can fail: a run with 0 tests, a changed output or a wrong answer ends with an error.
- Separate test ports: tests can run while the servers are running.

## Stack

- Valk 0.12: language, compiler, test runner, lint and formatter in one binary.
- Bash: the scripts, compatible with the bash 3.2 of macOS.
- curl and nc: send real HTTP and TCP requests in the verifications.

## Setup

Install Valk 0.12 from [valk-lang.dev](https://valk-lang.dev/), then check it:

```bash
./scripts/setup.sh
```

## Run one poc

```bash
cd interfaces-shapes
./run.sh
./test.sh
```

## What we learned about Valk 0.12

- `each 1 .. 3` has a start and a count. It is not a start and an end.
- `global` is one copy per thread. Use `shared` with a `Lock` for data used by all threads.
- In `sort(func)`, the function returns true when `a` goes after `b`.
- Interface methods with no body end with `;`.
- Data inside a `lock` block must be cloned before it is given to the JSON encoder.
- With a `valk.json` in the folder, `valk test ./src ./tests` did not find the namespaces, so the pocs have no `valk.json` and `setup.sh` checks the version.

## Scripts

All scripts live in `scripts/` and run from any directory of the repository.

| Script | What it does |
|---|---|
| `./scripts/setup.sh` | Checks that Valk 0.12, curl and nc are installed |
| `./scripts/build-all.sh` | Builds the 13 pocs |
| `./scripts/test-all.sh` | Runs the unit and integration tests of the 13 pocs |
| `./scripts/unit-test.sh` | Runs only the lint, format check and unit tests |
| `./scripts/integration-test.sh` | Runs only the verification of the real programs |
| `./scripts/start-all.sh` | Starts the 2 servers and prints their links |
| `./scripts/status.sh` | Shows each server as UP or DOWN |
| `./scripts/stop-all.sh` | Stops the 2 servers |

Ports are declared in `scripts/ports.env`.

```bash
./scripts/setup.sh
./scripts/build-all.sh
./scripts/test-all.sh
./scripts/start-all.sh
./scripts/status.sh
./scripts/stop-all.sh
```

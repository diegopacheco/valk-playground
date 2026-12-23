<img src="logo.svg" alt="valk playground" width="360">

# valk-playground

13 small pocs written in [Valk](https://valk-lang.dev/), a compiled language with static types, garbage collection and coroutines. Each poc has its own folder, README, `run.sh` and tests, and shows one part of the language. No poc uses an external package.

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

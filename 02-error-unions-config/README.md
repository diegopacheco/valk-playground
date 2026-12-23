# Error unions in a config parser

Parses `key = value` text into a typed config. Every way it can fail is a named error that carries the data needed to fix it.

## How it works

1. `parse_pairs` skips blank lines and `#` comments and splits each line on the first `=`.
2. `load_config` checks the required keys and the port range from 1 to 65535.
3. A failure throws a variant of `ConfigError` with the key, the value or the line number.
4. `!>` passes an error up, `! throw .x` replaces it, and `! return` handles it.
5. `explain` matches on the error and builds the message.

## Architecture

![Architecture](architecture.svg)

## Features

- Typed errors: the function signature shows what can fail.
- Errors with data: a malformed line reports its line number.
- No exceptions: ignoring an error does not compile.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.core`: strings and maps, imported on its own.

## Design decisions

- `ConfigError` is a `union`, because an `enum` cannot carry data.
- `debug` is optional and off by default. `host` and `port` have no default, so a wrong config fails early.

## Files

| File | What it has |
|---|---|
| `src/config.valk` | the logic |
| `src/main.valk` | entry point |
| `tests/config_test.valk` | 5 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
```

Output:

```text
ok, localhost:8080 debug=true
error, missing key: port
error, invalid port: 99999
error, malformed line: 2
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 5 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

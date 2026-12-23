# Regex log analyzer

Reads a web server access log and prints the requests, bytes, server errors, status codes and top paths.

## How it works

1. `main.valk` reads the file given as an argument, or `data/access.log`.
2. One regex with 5 groups reads the address, method, path, status and size of each line.
3. The query string is removed, so `/products?page=1` and `/products?page=2` count as one path.
4. Lines that do not match are counted as skipped.

## Architecture

![Architecture](architecture.svg)

## Features

- Bad lines do not stop the report, and their number is shown.
- Any log file: pass the path to `run.sh`.
- A missing file ends with exit code 1.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.regex`: matches without backtracking, so a strange line cannot make it hang.
- `valk.fs`: reads the file.

## Design decisions

- The whole file is read into memory. This is simple and not made for logs of many gigabytes.
- Ties in the top paths are ordered by name, so the output never changes between runs.

## Files

| File | What it has |
|---|---|
| `src/analyzer.valk` | the logic |
| `src/main.valk` | entry point |
| `tests/analyzer_test.valk` | 6 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
./run.sh /path/to/access.log
```

Output:

```text
requests: 10, skipped lines: 1, bytes: 7664
server errors: 20 percent
  status 200: 5
  status 201: 1
  status 304: 1
  status 404: 1
  status 500: 1
  status 503: 1
top paths:
  /products: 3
  /cart: 2
  /home: 2
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 6 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

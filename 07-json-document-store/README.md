# JSON document store

A small user database saved in one JSON file. It survives a restart and refuses damaged files.

## How it works

1. `UserStore.open` reads the file with `json.decode_to[Array[User]]`, or starts empty when there is no file.
2. `add` checks that the email is not used and gives the next id.
3. `save` writes the whole list with `fs.write_atomic`.
4. `main.valk` works in a temp directory and deletes it at the end.

## Architecture

![Architecture](architecture.svg)

## Features

- Typed JSON: the file becomes `User` objects with no mapping code.
- Atomic write: a crash in the middle of a save keeps the old file.
- Damaged file check: it is an error, never an empty store that would later overwrite the data.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.json`: typed encode and decode.
- `valk.fs`: atomic write and temp directories.

## Design decisions

- The file is rewritten on every change. This is simple and fits small data only.
- The next id is the highest id plus 1, so deleting the last user frees its id.
- There is no lock on the file, so only one process should use it.

## Files

| File | What it has |
|---|---|
| `src/main.valk` | entry point |
| `src/store.valk` | the logic |
| `tests/store_test.valk` | 5 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
```

Output:

```text
users after reopening the file: 2
  1 Ana [admin, dev]
  3 Cid []
devs: Ana
rejected, email already used: ana@mail.test
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 5 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

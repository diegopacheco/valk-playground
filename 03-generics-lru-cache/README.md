# Generic LRU cache

A cache with a fixed size for any key and value type. When it is full, it drops the entry that was not used for the longest time.

## How it works

1. `HashMap[K, Node[K, V]]` finds an entry by key.
2. A doubly linked list keeps the entries from newest to oldest.
3. `get` moves the entry to the front.
4. `put` removes the old entry for the key, evicts the oldest one when full, and adds the new one at the front.

## Architecture

![Architecture](architecture.svg)

## Features

- Generics: the same class stores `String` to `int` and `int` to `String`.
- Constant time: `get`, `put` and `remove` do not scan the entries.
- Null for a miss: `get` returns `?V`, so a miss is not an error.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.core`: gives `HashMap` and `Array`.

## Design decisions

- A map alone has no use order and a list alone is slow to search, so the cache uses both.
- A capacity of 0 stores nothing.

## Files

| File | What it has |
|---|---|
| `src/lru_cache.valk` | the logic |
| `src/main.valk` | entry point |
| `tests/lru_cache_test.valk` | 5 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
```

Output:

```text
filled: c b a
after reading a: a c b
after adding d: d a c
b is cached: false
square of 3: nine
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 5 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

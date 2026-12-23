# Interfaces and shapes

Different shapes behind one interface. The code that adds areas or picks the largest shape never knows which kind it has.

## How it works

1. `Shape` declares `name`, `area` and `perimeter`. Methods without a body end with `;`.
2. `Circle` and `Rectangle` declare `is Shape` and give their own formulas.
3. `total_area` folds a mixed `Array[Shape]` with `reduce`.
4. `largest` uses `max_by` on the area and returns `?Shape`, which is null when the list is empty.

## Architecture

![Architecture](architecture.svg)

## Features

- Interfaces: new shapes need no change in `total_area` or `largest`.
- Nullable result: the caller must handle the empty list, so it cannot crash.
- `?.` and `??`: read a name from a value that may be null.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.math`: gives `PI`.

## Design decisions

- `Array[Shape]` holds mixed kinds, so one loop handles all of them.
- A square is a `Rectangle` with equal sides, not a third class.

## Files

| File | What it has |
|---|---|
| `src/main.valk` | entry point |
| `src/shapes.valk` | the logic |
| `tests/shapes_test.valk` | 5 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
```

Output:

```text
circle: area 7.0685834705770345, perimeter 9.42477796076938
rectangle: area 10, perimeter 13
square: area 9, perimeter 12
total area: 26.068583470577035
largest: rectangle
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 5 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

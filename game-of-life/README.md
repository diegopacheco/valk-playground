# Game of life

The rules of Conway on a grid where the edges connect. A glider moves across the screen.

## How it works

1. `Grid.parse` reads rows of text, where `#` is a living cell.
2. `neighbours` counts the 8 cells around, and the edges wrap.
3. `next` builds a new grid: 3 neighbours give life, 2 keep it, anything else ends it.
4. `after` runs many generations.

## Architecture

![Architecture](architecture.svg)

## Features

- Pure steps: `next` never changes the old grid.
- Known patterns as tests: block, blinker and glider have published results.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.core`: gives `Array` and `String`.

## Design decisions

- One flat `Array[bool]` with `y * width + x` is simpler than an array of arrays.
- The width and height are added before subtracting 1, because an unsigned number cannot go below 0.
- The grid must be at least 3 by 3, or a cell would count the same neighbour twice.

## Files

| File | What it has |
|---|---|
| `src/grid.valk` | the logic |
| `src/main.valk` | entry point |
| `tests/grid_test.valk` | 5 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
```

Output:

```text
generation 0, population 5
.#......
..#.....
###.....
........
........
........
generation 4, population 5
........
..#.....
...#....
.###....
........
........
generation 8, population 5
........
........
...#....
....#...
..###...
........
generation 12, population 5
........
........
........
....#...
.....#..
...###..
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 5 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

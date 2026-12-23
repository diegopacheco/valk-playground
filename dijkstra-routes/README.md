# Shortest routes with Dijkstra

Finds the shortest road between cities and says when there is no road or no such city.

## How it works

1. `RoadMap` stores the roads that leave each city.
2. A `Heap[Stop]` gives the closest city not visited yet.
3. Each road is kept only when it gives a shorter distance.
4. `trace` walks back through `previous` to list the cities.

## Architecture

![Architecture](architecture.svg)

## Features

- Shortest path: a trip through more cities wins when it is shorter.
- One way and two way roads: `add_road` and `connect`.
- Two different errors: unknown city and no route.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.core`: gives `Heap` and `HashMap`.

## Design decisions

- The heap may hold old entries for a city. They are skipped when they come out, which is simpler than updating them.
- Distances are `uint`. Dijkstra gives wrong answers with negative distances, and the type makes them impossible.
- The distances are rounded values for this poc, not map data.

## Files

| File | What it has |
|---|---|
| `src/main.valk` | entry point |
| `src/routes.valk` | the logic |
| `tests/routes_test.valk` | 6 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
```

Output:

```text
Porto Alegre > Florianopolis > Curitiba (760 km)
Porto Alegre > Florianopolis > Curitiba > Sao Paulo > Rio de Janeiro (1600 km)
no route from Porto Alegre to Manaus
unknown city: Atlantis
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 6 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

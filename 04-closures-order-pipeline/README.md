# Closures in an order pipeline

Turns a list of orders into revenue, totals per category and top customers, then prices an order through a list of discounts.

## How it works

1. `filter` keeps the paid orders and `reduce` adds the cents.
2. `HashMap.add` builds the totals per category and per customer.
3. `top_customers` sorts by total spend, then by name.
4. `percent_off` and `amount_off` return closures that remember their amount.
5. `apply_all` runs the price through the discounts in order.

## Architecture

![Architecture](architecture.svg)

## Features

- Closures as values: a new discount is a function and needs no new class.
- Money in cents: whole numbers have no rounding drift.
- Stable ranking: equal totals are ordered by name.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.core`: gives `filter`, `map`, `reduce` and `sort`.

## Design decisions

- The function type is `fn(uint)(uint)`. The return type goes in its own parentheses.
- In `sort(func)`, the function returns true when `a` goes after `b`. This is the opposite of many languages.
- `amount_off` stops at 0, because subtracting past 0 is wrong for an unsigned number.

## Files

| File | What it has |
|---|---|
| `src/main.valk` | entry point |
| `src/orders.valk` | the logic |
| `tests/orders_test.valk` | 6 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
```

Output:

```text
revenue in cents: 13998
  books: 4200
  games: 8499
  music: 1299
top customers: ana, bob
10000 cents after 10 percent off then 500 off: 8500
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 6 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

# Hash chain with proof of work

A small blockchain. Changing old data breaks the chain, and the program says at which block.

## How it works

1. Each block stores the hash of the block before it.
2. `add` raises the nonce until the SHA-256 hash starts with 3 zeros.
3. `first_invalid` checks every index, link, hash and difficulty, and returns the first bad block.
4. `main.valk` changes a payment and shows that the change is found.

## Architecture

![Architecture](architecture.svg)

## Features

- Change detection: finds edited, removed and mined again blocks.
- Proof of work: rewriting history costs work for every later block.
- Same result every run: blocks have no timestamp.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.crypto`: gives SHA-256.

## Design decisions

- The digest joins the fields with `|` and puts the data last, so two different blocks cannot build the same text.
- A change in the last block that is mined again is not found, because no later block points to it. Real chains solve this with many nodes.

## Files

| File | What it has |
|---|---|
| `src/chain.valk` | the logic |
| `src/main.valk` | entry point |
| `tests/chain_test.valk` | 6 unit tests |
| `expected.txt` | the output that `run.sh` must print |

## Run

```bash
./run.sh
```

Output:

```text
block 0 nonce 11554 hash 0008d6a607aadf5a
block 1 nonce 3191 hash 0008cf8b9d32bfe7
block 2 nonce 7571 hash 000f8a8e94ebe7b0
chain is valid
after changing block 1 the chain is broken at block 1
```

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 6 unit tests, and then compares the output of `run.sh` with `expected.txt`. It exits with an error on the first failure.

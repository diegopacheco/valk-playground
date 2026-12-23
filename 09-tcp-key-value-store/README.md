# TCP key value store

A small in memory key value server with a text protocol over TCP. Many clients share the same data.

## How it works

1. `net.tcp_server` listens, and each client gets its own coroutine with `co talk(...)`.
2. `LineReader` joins the packets and returns only complete lines.
3. `KvStore.execute` runs one command and returns one line.

## Architecture

![Architecture](architecture.svg)

## Features

- Many clients: one that is idle does not block the others.
- Split packets: a command cut in two is executed once it is complete.
- Line limit: a client that sends more than 64 KiB without a new line is disconnected.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.net`: TCP server and connections.

## API

One command per line, one answer per line.

| Command | Answer |
|---|---|
| `PING` | `PONG` |
| `SET key value` | `OK` |
| `GET key` | the value, or `NIL` |
| `DEL key` | `1` when it existed, or `0` |
| `COUNT` | number of keys |

Anything else gets a line that starts with `ERR`.

With the server running, in a second terminal:

```bash
printf 'SET city porto alegre\nGET city\n' | nc -w 5 localhost 6390
```

## Design decisions

- All clients run on one thread and a command never waits in the middle, so the map needs no lock.
- `split(" ", 3)` keeps the spaces inside a value.
- The protocol has no login, so the server listens only on the local machine.

## Files

| File | What it has |
|---|---|
| `src/main.valk` | entry point |
| `src/server.valk` | TCP server |
| `src/store.valk` | the logic |
| `tests/store_test.valk` | 6 unit tests |
| `verify.sh` | starts the server on a test port and checks real requests |

## Run

```bash
./run.sh
```

The server listens on port 6390, set in `scripts/ports.env`. Stop it with Ctrl-C. Another port can be passed: `./run.sh 9000`.

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 6 unit tests, and then `verify.sh` against the real server. It exits with an error on the first failure.

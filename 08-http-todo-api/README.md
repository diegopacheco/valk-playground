# HTTP todo API

A REST API for todos served by several worker threads. The data lives in memory and is lost on restart.

## How it works

1. `http.Server` runs `handle` on its worker threads.
2. `http.Router` finds the handler by method and path, and `@id` captures a part of the path.
3. Handlers check the input and lock the store.
4. `TodoStore` has the rules and knows nothing about HTTP, so the unit tests need no server.
5. Each `TodoError` becomes a status code in `todo_failure`.

## Architecture

![Architecture](architecture.svg)

## Features

- Clear errors: 400 for bad input, 404 for unknown, 405 for a wrong method.
- Safe under parallel requests: 40 parallel creates get 40 different ids.
- Clean stop: Ctrl-C lets running requests finish.

## Stack

- Valk 0.12: compiles to one native binary.
- `valk.http`: server and router with no other library.
- `valk.json`: encode and decode.

## API

| Method | Path | Body | Answer |
|---|---|---|---|
| GET | `/health` | | 200 `{"status":"ok"}` |
| GET | `/todos` | | 200 list of todos |
| POST | `/todos` | `{"title":"learn valk"}` | 201 todo, or 400 |
| GET | `/todos/@id` | | 200 todo, or 404 |
| PUT | `/todos/@id/done` | | 200 todo, or 404 |
| DELETE | `/todos/@id` | | 204, or 404 |

A todo is `{"id":1,"title":"learn valk","done":false}`. An error is `{"error":"title is required"}`.

With the server running, in a second terminal:

```bash
curl -X POST http://localhost:8088/todos -d '{"title":"learn valk"}'
curl -X PUT http://localhost:8088/todos/1/done
curl http://localhost:8088/todos
```

## Design decisions

- The store is `shared` and not `global`. A `global` is one copy per thread, so each worker would have its own todos.
- A todo is cloned inside the lock before it is encoded, because the JSON encoder does not accept locked data.
- The body is read with `json.decode(req.body)`. `req.json()` would parse it as a form when the client sends the default curl content type.

## Files

| File | What it has |
|---|---|
| `src/api.valk` | routes and HTTP answers |
| `src/main.valk` | entry point |
| `src/todos.valk` | the logic |
| `tests/todos_test.valk` | 5 unit tests |
| `verify.sh` | starts the server on a test port and checks real requests |

## Run

```bash
./run.sh
```

The server listens on port 8088, set in `scripts/ports.env`. Stop it with Ctrl-C. Another port can be passed: `./run.sh 9000`.

## Test

```bash
./test.sh
```

It runs the lint and format checks, the 5 unit tests, and then `verify.sh` against the real server. It exits with an error on the first failure.

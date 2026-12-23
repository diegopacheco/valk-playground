<img src="logo.svg" alt="valk playground" width="360">

# valk-playground

13 small pocs written in [Valk](https://valk-lang.dev/), a compiled language with static types, garbage collection and coroutines. Each poc has its own folder, README, `run.sh` and tests, and shows one part of the language. No poc uses an external package.

## About Valk

Valk is an open source language (MIT license) that compiles to native binaries. Its goal, in the words of its authors, is "the simplicity of Go with the performance of Rust". The compiler is written in Valk and uses LLVM 22 inside. The pocs in this repository use version 0.12.

```rust
union AgeError {
    not_a_number
    too_young(uint)
}

fn read_age(text: String) uint !AgeError {
    let age = text.to_uint() ! throw .not_a_number
    if age < 18 : throw .too_young(age)
    return age
}

fn describe(text: String) String {
    let age = read_age(text) ! return match E {
        .not_a_number => "not a number"
        .too_young(age) => "%age is too young"
    }
    return "welcome, age %age"
}

fn main() {
    let tasks = Array[String]{ "42", "12", "abc" }.map(fn(text) => co describe(text))
    each tasks as task : println(await task)
}
```

It prints:

```text
welcome, age 42
12 is too young
not a number
```

### Philosophy

- Simple to write, fast to run: you do not manage memory or lifetimes, because the problem you are solving is already hard enough.
- Errors are part of the function signature: every caller must decide what to do. There are no exceptions.
- Null is part of the type: `String` is never null, and `?String` must be checked before it is used.
- Safe by default: operations that can break memory safety only compile inside `@unsafe`.
- Same behaviour on every run: the memory of a thread is collected when it reaches an allocation limit, with no timer and no background thread.
- Batteries included: HTTP, JSON, crypto, regex and compression come with the language.

### Features

| Feature | What it gives you |
|---|---|
| Static types with inference | Mistakes are found at build time, and most types do not need to be written |
| Generics and interfaces | One implementation for many types |
| Error unions | Errors that carry data and are handled with `!`, `!>` or `match` |
| Closures | Functions as values. A `local fn` closure uses no heap memory |
| Coroutines | `co` starts one and `await` gets the result. Each stack starts at 4 to 32 KB and grows |
| Threads | `Channel`, `Lock`, `RwLock` and atomic values to share data between CPU cores |
| Garbage collection | No manual free. Manual memory is still possible in `@unsafe` code |
| C libraries | Calls C functions directly, and structs have the same layout as in C |
| Standard library | HTTP/1.1, HTTP/2, HTTP/3, WebSockets, TCP, JSON, regex, crypto, compression, templates, time zones |
| Tools | Build, test, benchmark, lint, format, docs and editor support in one `valk` command |
| Packages | `vman` installs packages from [vpkg.dev](https://vpkg.dev) and switches Valk versions |
| Cross compiling | Builds for another system with `--target` |

Valk runs on Linux and macOS (x64 and arm64) and on Windows (x64).

### How memory works

Most garbage collectors visit every living object again on each collection. Valk remembers the result of the last collection and only looks at what changed since then.

- Each object has one owner, and other references to it are counted. When the owner goes away, the object and everything it owns are freed, including cycles.
- Each thread has its own memory, so collecting one thread does not stop the others.
- A large heap that does not change costs almost nothing to collect.
- The price: writing a reference into an object does a little extra work, and dropping a very large structure takes time. The Valk team measured about 14 ms to drop a list of 1 million nodes.
- Objects shared between threads use a second, slower collector.

### Concurrency

- A coroutine always stays on the thread where it started. Waiting for the network or a timer pauses only that coroutine.
- Coroutines are for waiting on many things. Threads are for using many CPU cores.
- A `global` is one copy per thread. Data for all threads must be `shared`, atomic or inside a `Lock`.

### Performance

#### Published by the Valk team

These were not run again for this repository. They come from the [Valk repository](https://github.com/valk-lang/valk#benchmarks), on an AMD Ryzen 5 7600X, with Valk 0.12.0, Go 1.27.5 and Rust 1.97.1. The best result of each row is in bold.

| Benchmark | Valk | Go | Rust |
|---|---:|---:|---:|
| HTTP hello world, requests per second | **8.35 million** | 4.20 million | 4.89 million |
| Binary tree | **0.31 s** | 1.30 s | 2.47 s |
| Dynamic JSON | **0.19 s** | 2.11 s | 0.42 s |
| LRU cache | **0.30 s** | 0.76 s | 0.50 s |
| Merkle trees | **0.29 s** | 1.18 s | 1.58 s |
| Spectral norm, 4 workers | 0.63 s | **0.61 s** | 0.63 s |

- Valk wins by the most where many small objects are created. In pure math the three are about equal.
- Rust often uses less memory: 2.6 MB against 8.5 MB for Valk in dynamic JSON.
- The HTTP test compares the Valk server with hyper (Rust) and fasthttp (Go), and sends 16 requests at a time per connection. A real application does more work per request, so expect a smaller difference.

#### Measured with the pocs

Measured on an Apple Silicon Mac with Valk 0.12.0. Your numbers will be different.

Counting the prime numbers below 5 million with the code of `threads-worker-pool`, built with `--release`, median of 5 runs:

| Threads | Time | Speedup |
|---:|---:|---:|
| 1 | 395 ms | 1.0x |
| 2 | 200 ms | 2.0x |
| 4 | 108 ms | 3.7x |
| 8 | 55 ms | 7.2x |

Clean build time and binary size, one run each:

| Poc | Debug build | Release build | Release binary |
|---|---:|---:|---:|
| `interfaces-shapes` | 0.12 s | 0.78 s | 0.2 MB |
| `http-todo-api` | 0.55 s | 5.57 s | 6.7 MB |

`run.sh` makes a debug build, which is faster to compile. For speed, build with `valk build ./src -o build/app --release`.

### When to use it

Good fit:

- Web servers, APIs and network tools.
- Command line programs that should be one small binary.
- Programs with a large heap that changes little, such as caches.

Think twice:

- Valk is young and still changes. Version 0.12 replaced some syntax of 0.11, and `valk fix` helps to migrate.
- It has fewer packages, answers and developers than Go or Rust.
- It is not made for very low level control, such as custom assembly.
- Windows on arm64 is not supported.

### Learn more

- [Documentation](https://valk-lang.dev/docs)
- [How the garbage collector works](https://valk-lang.dev/blog/stateful-garbage-collection)
- [What is new in 0.12](https://valk-lang.dev/blog/valk-0-12)
- [Source code](https://github.com/valk-lang/valk)
- [Playground in the browser](https://try.valk-lang.dev)

## How the pocs work

1. Each poc has its logic in `src/` and its unit tests in `tests/`. Both are compiled together by `valk test ./src ./tests`.
2. `run.sh` builds `build/app` and runs it.
3. `test.sh` runs the lint, the format check and the unit tests, then verifies the real program.
4. For 11 pocs the output of `run.sh` must match `expected.txt`.
5. For the 2 servers, `verify.sh` starts the server on a test port, sends real requests and stops it.

## Architecture

![Architecture](architecture.svg)

## Features

- One folder per poc: each one can be read and run alone.
- Checks that can fail: a run with 0 tests, a changed output or a wrong answer ends with an error.
- Separate test ports: tests can run while the servers are running.

## Stack

- Valk 0.12: language, compiler, test runner, lint and formatter in one binary.
- Bash: the scripts, compatible with the bash 3.2 of macOS.
- curl and nc: send real HTTP and TCP requests in the verifications.

## Setup

Install Valk 0.12 from [valk-lang.dev](https://valk-lang.dev/), then check it:

```bash
./scripts/setup.sh
```

## Run one poc

```bash
cd interfaces-shapes
./run.sh
./test.sh
```

## What we learned about Valk 0.12

- `each 1 .. 3` has a start and a count. It is not a start and an end.
- `global` is one copy per thread. Use `shared` with a `Lock` for data used by all threads.
- In `sort(func)`, the function returns true when `a` goes after `b`.
- Interface methods with no body end with `;`.
- Data inside a `lock` block must be cloned before it is given to the JSON encoder.
- With a `valk.json` in the folder, `valk test ./src ./tests` did not find the namespaces, so the pocs have no `valk.json` and `setup.sh` checks the version.

## Scripts

All scripts live in `scripts/` and run from any directory of the repository.

| Script | What it does |
|---|---|
| `./scripts/setup.sh` | Checks that Valk 0.12, curl and nc are installed |
| `./scripts/build-all.sh` | Builds the 13 pocs |
| `./scripts/test-all.sh` | Runs the unit and integration tests of the 13 pocs |
| `./scripts/unit-test.sh` | Runs only the lint, format check and unit tests |
| `./scripts/integration-test.sh` | Runs only the verification of the real programs |
| `./scripts/start-all.sh` | Starts the 2 servers and prints their links |
| `./scripts/status.sh` | Shows each server as UP or DOWN |
| `./scripts/stop-all.sh` | Stops the 2 servers |

Ports are declared in `scripts/ports.env`.

```bash
./scripts/setup.sh
./scripts/build-all.sh
./scripts/test-all.sh
./scripts/start-all.sh
./scripts/status.sh
./scripts/stop-all.sh
```

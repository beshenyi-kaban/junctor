# Junctor

Junctor is an Eiffel library for **railway interlocking logic** — route
requesting, point (switch) locking, signal aspect computation, and train
detection integration. It is intended for **non-vital simulation and
dispatcher decision-support tools**, not for safety-critical deployment.

## Features

- Track topology model (nodes, edges, points, signals, track circuits)
- Route table loader (YAML-style flat config, see `config/example.layout`)
- Interlocking kernel: route request → conflict check → lock acquire →
  signal proceed
- Approach locking with configurable release timer
- Flank protection (opposing point detection)
- Event log with rotating file sink
- Dispatcher facade for higher-level control panels

## Building

Junctor uses EiffelStudio. Open `junctor.ecf` and compile, or:

    ec -config junctor.ecf -finalize

Tested with EiffelStudio 23.05 on Linux (gcc 13).

## Usage

```eiffel
create dispatcher.make_from_layout ("config/example.layout")
if dispatcher.request_route ("R_A1_to_B3") then
    -- signal cleared
end
```

See `src/dispatcher.e` for the public API.

## Design notes

The interlocking kernel is single-threaded. Concurrent dispatcher panels
should serialize calls externally (the `MUTEX` wrapper in
`src/concurrency.e` is provided for convenience).

Event logging is append-only and lock-free; timestamps come from the
monotonic clock so logs remain ordered across DST transitions.

## Limitations

- No support for tramway / dual-gauge layouts
- Approach locking timer resolution is 1 second
- Single-region only (no inter-area route handover)

## License

BSD-3-Clause.

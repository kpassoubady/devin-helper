# Performance Best Practices

Apply these rules when reviewing Java, Ruby, or Go files. Use the **Review Findings Format** and **Severity Guidance** in `rules/file-type-review-mapping.md`.

---

## Java

**Critical**
- String concatenation (`+`) inside a loop — use `StringBuilder`
- Database query or file I/O inside a loop
- N+1 pattern: loading a collection, then querying each item individually

**Major**
- `ArrayList.contains()` or `LinkedList.get(index)` in a loop — use `HashSet` or index appropriately
- Creating new objects inside a tight loop that could be reused (e.g., `new SimpleDateFormat(...)` per iteration)
- Synchronous blocking call (`Thread.sleep`, blocking I/O) on a thread that serves user requests

**Minor**
- Repeated `String.split()`, `Pattern.compile()`, or regex compilation that could be cached as a static field
- Unnecessary `toString()` + re-parse in a hot path

---

## Ruby

> **Scale context**: Ruby files in this codebase serve **millions of endpoints**. Every per-request inefficiency is multiplied at scale — treat per-request issues as Critical or Major, not Minor.

**Critical**
- N+1 query: accessing an association inside a loop without eager loading (`.includes`, `.eager_load`, `.preload`) — each iteration issues a DB query; at scale this saturates the DB connection pool
- `.all` or `.where` on a high-volume model with no `.limit` — full table scan; can take down the DB under concurrent load
- ActiveRecord query (`.find`, `.where`, `.count`) inside an `each`/`map` loop — every iteration hits the database
- Per-request object allocation in a hot path that triggers frequent GC pauses

**Major**
- `.length` called on a lazy ActiveRecord relation — triggers a full load instead of `COUNT`; use `.count` on the unloaded relation
- Missing `.select(...)` field narrowing — loads all columns unnecessarily at millions of requests per day
- `sleep` or blocking I/O on a request-serving thread — ties up a Puma/Unicorn worker; at traffic this exhausts the thread pool
- Regex literal compiled inside a loop — extract to a constant (`PATTERN = /…/` outside the method)
- Synchronous external HTTP call in a request path without a timeout — one slow downstream = one blocked thread; at scale = thread starvation

**Minor**
- `map` followed by `flatten(1)` where `flat_map` is equivalent — minor allocation overhead
- Repeated string interpolation building the same base string in a loop — cache in a variable

---

## Go

> **Scale context**: Go services in this codebase handle **millions of endpoints**. Goroutine leaks, per-request heap allocations, and missing deadlines compound at scale.

**Critical**
- String concatenation with `+` inside a loop — use `strings.Builder`
- Database query or file I/O (`db.Query`, `os.ReadFile`, HTTP call) inside a loop — each iteration adds a round-trip; saturates connection pools under concurrent load
- Unbounded goroutine spawn (`go func()` inside a loop with no worker pool or semaphore) — at traffic scale this exhausts memory and goroutine scheduler capacity
- Missing `defer resp.Body.Close()` on HTTP responses — goroutine and FD leak; at millions of requests this exhausts OS file descriptors

**Major**
- Missing `context.WithTimeout` on HTTP clients, DB queries, or gRPC calls — slow downstream = leaked goroutine per request; at scale = OOM or latency spikes
- Missing DB connection pool limit (`db.SetMaxOpenConns`) — default is unlimited; under traffic this can exhaust DB server connections
- Repeated `json.Marshal`/`json.Unmarshal` on the same unchanged object in a hot path — cache the serialized form
- Overly broad `sync.Mutex` lock scope blocking unrelated goroutines — creates lock contention at high concurrency

**Minor**
- `fmt.Sprintf` used for simple string concatenation — use `+` or `strings.Builder` for non-formatted joins
- Interface boxing of value types in a tight loop causing excessive heap allocations
- Missing `sync.Pool` for frequently allocated short-lived objects in hot paths

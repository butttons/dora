# ADR-003: Atomic Cache and Incremental Parity

- **Status:** Accepted
- **Invariants:** `CAC-01`, `CAC-02`

## Context

Dora stores its binary cache outside the repository under `$XDG_CACHE_HOME/dora/<fnv1a64>.bin` (default `~/.cache/dora/`), paired with a sibling `.res` file for `ResolvedProject` keyed by a manifest fingerprint. Because concurrent invocations and interrupted writes can happen in CI or coding-agent workflows, caching must never corrupt queries or return stale graph results.

## Decision

1. Cache writes must be atomic (write-then-rename) so readers observe either a complete previous snapshot or a complete new snapshot, never a partial file.
2. Cache reads validate format and integrity; missing, truncated, or corrupted `.bin`/`.res` files fall back transparently to a clean rebuild without crashing.
3. Incremental refresh (`load_or_refresh` using mtime/size checks and manifest fingerprinting) must yield the same graph semantics as a cold `--no-cache` scan.

## Invariants

- **`CAC-01` (Cold/warm/incremental parity):** Query outputs on a warm cache and after adding, modifying, or deleting files match the results of a cold `--no-cache` run on the same repository state.
- **`CAC-02` (Corrupt-cache resilience & atomic writes):** Truncated or invalid `.bin` / `.res` cache files never crash Dora and trigger clean recovery without leaving partial artifacts behind.

## Verification

- `src/invariants_cache_cli_tests.blood` verifies `CAC-01` and `CAC-02` via `blood test` using isolated temporary cache roots.
- Complements the existing 130 `blood test` unit, v3.2, and e2e tests (including `src/index_tests.blood` and `src/e2e_tests.blood`).

## Consequences

- Any change to `FileFacts` or `ResolvedProject` serialization must preserve cache validation and manifest invalidation rules.
- Cache bugs should fail open to a fresh scan rather than returning corrupt data.

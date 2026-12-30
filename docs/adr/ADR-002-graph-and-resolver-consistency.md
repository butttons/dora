# ADR-002: Graph and Resolver Consistency

- **Status:** Accepted
- **Invariants:** `RES-01`, `RES-02`, `RES-03`

## Context

Dora's queries (`inspect`, `refs`, `impact`, `deps`, `path`, `health`) all depend on a single `CodeGraph` constructed from `FileFacts` and `ResolvedProject`. If resolver outputs, adjacency lists, or reference indices drift out of sync, query results become contradictory or point outside the indexed file set.

## Decision

1. Every resolved internal dependency edge targets a canonical indexed file path present in `CodeGraph`; external or unresolved imports remain distinct from internal graph edges.
2. Forward (`deps`) and reverse (`rdeps` / `impact`) adjacency lists are exact transposes of the same edge set, with deterministic ordering independent of worker scheduling order.
3. Symbol definitions and exact reference sites are indexed consistently against `FileFacts` so `refs`, `inspect`, and `health --dead` agree on reachability and definitions.

## Invariants

- **`RES-01` (Closed internal edge set):** Every resolved internal edge connects indexed source and target files within the graph; no dangling internal target indices exist.
- **`RES-02` (Bidirectional adjacency symmetry):** For all indexed files `u` and `v`, `v` appears in `deps(u)` if and only if `u` appears in `rdeps(v)`.
- **`RES-03` (Resolver determinism & fixture accuracy):** Re-resolving the same project produces identical edges and symbol mappings, including expected cross-file imports and types on `test/fixtures/` (`tsconfig.json`, `sample.ts`, `app.ts`).

## Verification

- `src/invariants_parse_resolve_tests.blood` checks `RES-01..RES-03` invariants via `blood test`.
- `test/fixtures/` provides the minimal TypeScript fixture project (`app.ts` importing `Logger`, `LogLevel`, `createLogger`, and `DEFAULT_LOG_LEVEL` from `./sample`).
- Builds on the existing 130 `blood test` unit, v3.2, and e2e tests (including `src/resolve_tests.blood` and the per-language v3.2 resolver suites).

## Consequences

- Graph mutations and resolver optimizations must preserve edge closure and `deps`/`rdeps` symmetry.
- Non-deterministic map or parallel iteration orders must be normalized before caching or query output.

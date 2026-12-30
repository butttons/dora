# Architecture Decision Records (ADRs)

Dora v3 records its core engineering principles and testable invariants here. Each ADR is intentionally brief (`<= 80` lines) and maps its invariant IDs to automated checks.

## Verification Baseline

- **Unit, v3.2, and e2e suite:** 130 existing `blood test` tests across `src/*_tests.blood` (scanners, resolvers, index/cache, and end-to-end CLI behavior).
- **Principle invariant suites:** `src/invariants_parse_resolve_tests.blood` and `src/invariants_cache_cli_tests.blood`.
- **Fixture project:** `test/fixtures/` (`tsconfig.json`, `sample.ts`, `app.ts`) for deterministic TypeScript import/symbol resolution checks.
- **Multi-language corpus harness:** `scripts/bench-corpus.sh` runs cold (`--no-cache`), warm, and `health --dead --json` passes across 8 real repositories (Kotlin, TypeScript, Go, Rust, Python, Astro+MD, Swift, and Blood/self) and fails on any non-zero exit/crash.

## Index

| ADR | Principle | Invariants | Enforced by |
| --- | --- | --- | --- |
| [ADR-001](ADR-001-polyglot-scanning-and-safety.md) | Polyglot scanning and crash safety | `PAR-01..PAR-02` | `src/invariants_parse_resolve_tests.blood`, `scripts/bench-corpus.sh` |
| [ADR-002](ADR-002-graph-and-resolver-consistency.md) | Graph and resolver consistency | `RES-01..RES-03` | `src/invariants_parse_resolve_tests.blood`, `test/fixtures/` |
| [ADR-003](ADR-003-atomic-cache-and-incremental-parity.md) | Atomic cache and incremental parity | `CAC-01..CAC-02` | `src/invariants_cache_cli_tests.blood` |
| [ADR-004](ADR-004-json-cli-and-mcp-contract.md) | JSON CLI and MCP contract | `CLI-01..CLI-02` | `src/invariants_cache_cli_tests.blood` |

## Conventions

- Keep each ADR focused on one durable principle, decision, tradeoffs, and enforceable invariants.
- Run `blood check && blood lint && blood test` before finalizing changes that affect any invariant.
- Do not add speculative invariants without a corresponding test or harness check.

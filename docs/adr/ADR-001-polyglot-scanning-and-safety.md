# ADR-001: Polyglot Scanning and Safety

- **Status:** Accepted
- **Invariants:** `PAR-01`, `PAR-02`

## Context

Dora indexes 10 built-in languages (TypeScript/JavaScript, Rust, Go, Python, Swift, Kotlin, Blood, Astro, SQL, Markdown/MDX) plus a generic fallback without SCIP indexers or tree-sitter WASM. Real repositories contain malformed syntax, empty files, binary-like or non-ASCII bytes, deep nesting, and large generated directories.

## Decision

1. Language extractors must be total over arbitrary UTF-8/text inputs: they return structured `FileFacts` (or fall back safely) and never panic, trap, or abort the process.
2. Hot extraction paths use bounded line slicing (`line_slice_at(src, tok.start)`) instead of full-file rescans (`line_slice(src, line)`), keeping per-file work predictable.
3. Workspace scanning skips known build, cache, and VCS directories (`.git`, `node_modules`, `dist`, `target`, `.next`, `.expo`, `.wrangler`, `build`, `.turbo`, `.blood`, `.dora`, `.build`, `.swiftpm`) and runs extraction in parallel via `std.tasks.par_map`.

## Invariants

- **`PAR-01` (Crash-free extraction on adversarial input):** Scanning empty, truncated, malformed, or syntactically invalid source across supported languages terminates cleanly without panicking and produces deterministic `FileFacts`.
- **`PAR-02` (Corpus and skip-dir safety):** Built-in extractors and scanner traversal survive real multi-language repositories with zero crashes and exclude ignored build/cache directories from indexing.

## Verification

- `src/invariants_parse_resolve_tests.blood` exercises `PAR-01` and `PAR-02` directly via `blood test`.
- `scripts/bench-corpus.sh` executes cold (`--no-cache`), warm, and `health --dead --json` runs across 8 repositories (Kotlin, TypeScript, Go, Rust, Python, Astro+MD, Swift, and Blood/self) and exits non-zero if any run crashes.
- Complements the existing 130 `blood test` unit, v3.2, and e2e tests in `src/*_tests.blood`.

## Consequences

- Extractors prioritize fault tolerance and predictable latency over full compiler-grade AST fidelity.
- Adding a new language extractor requires safe handling of malformed input and inclusion in corpus verification.

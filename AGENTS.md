# AGENTS.md

dora v3 is a standalone codebase graph & query CLI written in Blood (`blood 0.0.28+`).

## Layout

```text
src/
├── main.blood        # CLI parsing, dispatch, cache+graph orchestration
├── mcp.blood         # JSON-RPC 2.0 MCP server over stdio
├── lex.blood         # Shared tokenizer and O(1) line_slice_at helper
├── model.blood       # FileFacts, SymbolDef, ImportEntry, RefSite, Lang
├── index/
│   ├── scan.blood    # Walk, mtime/size incremental refresh, par_map extraction
│   ├── cache.blood   # Binary cache (.bin for FileFacts, .bin.res for ResolvedProject)
│   └── graph.blood   # CodeGraph, adjacency lists, symbol index, exact ref matching
├── lang/             # Per-language extractors (ts, rust, go, python, swift, kotlin, blood, astro, sql, md)
├── resolve/          # Workspace & import resolvers (ts, rust, go, python, kotlin, swift, blood, sql, md, jsonc, project)
├── query/            # map, ls, inspect, refs, impact, deps, path, health, status
├── format/           # Text and JSON formatters
└── *_tests.blood     # Unit & end-to-end tests
```

## Workflow

- **Inner loop:** `blood test` (runs affected sibling/caller tests quickly)
- **Finish gate:** `blood check && blood lint && blood test`
- **Build:** `blood build -o dora`
- **Install:** `cp ./dora ~/.local/bin/dora && chmod +x ~/.local/bin/dora`

## Architecture notes

- **Binary cache:** Stored at `$XDG_CACHE_HOME/dora/<fnv1a64>.bin` (default `~/.cache/dora/`). A sibling `.res` file caches `ResolvedProject` keyed by a manifest fingerprint (`package.json`, `pnpm-workspace.yaml`, `tsconfig*.json`, `jsconfig*.json`, `Cargo.toml`, `go.mod`, `pyproject.toml`, `package.blood`, `Package.swift`, `settings.gradle`, `settings.gradle.kts`, `build.gradle`, `build.gradle.kts`, `pom.xml`).
- **Incremental scanning:** `load_or_refresh` walks via `pkg/walk`, skips build/cache dirs (`.git`, `node_modules`, `dist`, `target`, `.next`, `.expo`, `.wrangler`, `build`, `.turbo`, `.blood`, `.dora`, `.build`, `.swiftpm`), and parses only dirty files with `std.tasks.par_map`.
- **Performance:** Use `line_slice_at(src, tok.start)` (O(line length)), never `line_slice(src, line)` (O(file size)), in hot extractors. Avoid cloning `Vec`s inside `Map` accumulation loops.
- **Principles & invariants:** See [docs/adr/README.md](docs/adr/README.md) (`ADR-001..ADR-004`).

## Conventions

- Follow Blood `0.0.28` idioms: `//` comments only, explicit `mut`/`move`, `pub`/`priv` visibility, `.Some`/`.None`/`.Ok`/`.Err`.
- No emojis. Errors to stderr as `{"error":"..."}` with exit code `1`.
- Never commit, push, or merge without explicit user approval.

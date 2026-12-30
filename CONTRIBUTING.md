# Contributing to dora

## Development setup

Requires [Blood](https://github.com/anomalyco/blood) `0.0.28+`.

```sh
git clone https://github.com/butttons/dora.git
cd dora
blood pkg fetch
blood check
blood test
```

## Building & installing locally

```sh
blood build -o dora
cp ./dora ~/.local/bin/dora
chmod +x ~/.local/bin/dora
dora --version
```

## Architecture

```text
src/
├── main.blood        # CLI parsing, dispatch, cache + graph orchestration
├── mcp.blood         # JSON-RPC 2.0 MCP server over stdio
├── lex.blood         # Shared tokenizer and O(1) line_slice_at helper
├── model.blood       # FileFacts, SymbolDef, ImportEntry, RefSite, Lang
├── index/
│   ├── scan.blood    # Walk, mtime/size incremental refresh, par_map extraction
│   ├── cache.blood   # Atomic binary cache (.bin + .bin.res)
│   └── graph.blood   # CodeGraph, adjacency lists, symbol index, exact ref matching
├── lang/             # Built-in extractors (ts, rust, go, python, swift, kotlin, blood, astro, sql, md)
├── resolve/          # Workspace & import resolvers (ts, rust, go, python, kotlin, swift, blood, sql, md, jsonc, project)
├── query/            # map, ls, inspect, refs, impact, deps, path, health, status
├── format/           # Text and JSON formatters
└── *_tests.blood     # Unit and end-to-end tests
```

See [AGENTS.md](./AGENTS.md) for Blood conventions, performance guidelines, and caching details, and [docs/adr/README.md](./docs/adr/README.md) for core engineering principles and invariants (`ADR-001..ADR-004`).

## Adding a language extractor

1. Add `src/lang/<lang>.blood` implementing symbol, import, and reference extraction using `lex.blood` and `line_slice_at`
2. Wire the extension mapping in `src/model.blood` and dispatch in `src/index/scan.blood`
3. Add resolver support under `src/resolve/` if the language has workspace/package manifests
4. Add tests in `src/*_tests.blood` and update `README.md` / `docs/public/llms.txt`

## Pull request checklist

- `blood check` passes
- `blood lint` passes with 0 warnings
- `blood test` passes
- If CLI commands, flags, or install steps changed, keep `SKILL.md`, `README.md`, `docs/public/llms.txt`, and `docs/src/pages/index.astro` in sync
- If `docs/` changed, `cd docs && bun run build` passes

## Running CI on PRs

CI does not run automatically on every push. A repository maintainer (`OWNER`, `MEMBER`, or `COLLABORATOR`) triggers the test suite on a pull request by commenting `/test` on the PR. The workflow checks out the PR's exact `head.sha`, runs `blood check`, `blood lint`, `blood test`, and the binary smoke suite, and reports the `ci/test` commit status back to that commit.

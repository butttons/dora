# dora v3

[![BloodPkg](https://bloodpkg.org/badge/butttons/dora.svg)](https://bloodpkg.org/pkg/butttons/dora/)

Fast, zero-config codebase graph & query CLI written in Blood (`0.0.28+`). Ships as a standalone ~2 MB binary with 10 built-in languages, full import resolvers across all 10 languages (TypeScript/JavaScript, Rust, Go, Python, Kotlin, Swift, Blood, Astro, SQL, Markdown/MDX), and an atomic binary cache under `~/.cache/dora`.

No SCIP indexer, no tree-sitter WASM, no SQLite, no `init`/`index`, no per-repo `.dora/` database.

## Install

### Quick install (macOS ARM64, Linux x64/ARM64)

```sh
curl -fsSL https://dora-cli.dev/install.sh | sh
```

Override the destination with `DORA_INSTALL_DIR` (defaults to `~/.local/bin`).

### Pre-built binaries (GitHub Releases)

```sh
# macOS (ARM64)
curl -fsSL https://github.com/butttons/dora/releases/latest/download/dora-darwin-arm64 -o dora
chmod +x dora && mkdir -p ~/.local/bin && mv dora ~/.local/bin/dora

# Linux (x64)
curl -fsSL https://github.com/butttons/dora/releases/latest/download/dora-linux-x64 -o dora
chmod +x dora && sudo mv dora /usr/local/bin/dora

# Linux (ARM64)
curl -fsSL https://github.com/butttons/dora/releases/latest/download/dora-linux-arm64 -o dora
chmod +x dora && sudo mv dora /usr/local/bin/dora
```

### Build from source

Requires Blood `0.0.28+`:

```sh
blood build -o dora
cp ./dora ~/.local/bin/dora
chmod +x ~/.local/bin/dora
dora --version
```

## Commands

```text
dora map                  Overview: languages, packages, entrypoints, hubs
dora ls [dir]             Files and subdirs with symbol/dep/rdep counts
dora inspect <target>     File or symbol defs + 1-hop context
dora refs <symbol>        Defs + exact/likely prod and test references
dora impact <target>      Transitive reverse dependents (--diff or --base <ref>)
dora changes [ref]        Impact of working tree changes, or diff against <ref>
dora deps <file>          Forward dependencies (--depth N)
dora path <from> <to>     Shortest dependency path
dora docs [search <q>]    List indexed markdown docs or search across them
dora health [mode]        --cycles | --dead | --smells | --unresolved
dora status               Cache and index stats
dora mcp                  Run JSON-RPC 2.0 MCP server over stdio
```

v2 compatibility aliases: `file`/`symbol`/`find`/`search`/`fn`/`class` -> `inspect`, `rdeps` -> `impact`, `adventure` -> `path`, `cycles`/`lost`/`smells` -> `health`, `init`/`index` -> `status`.

## Flags

- `--root DIR` — Repository root (default: `.`)
- `--limit N` — Max list items (default: `25`)
- `--depth N` — Traversal depth
- `--dir P` / `--path P` — Directory for `ls`
- `--diff` — Use dirty/untracked git files for `impact`
- `--base REF` — Diff `git merge-base(REF, HEAD)..HEAD` + dirty files
- `--cycles | --dead | --smells | --unresolved` — Health check mode
- `--json` — JSON output format (default is terse text)
- `--no-cache` — Bypass disk cache
- `--version` / `--help`

Errors are written to stderr as `{"error":"..."}` with exit code `1`.

## Built-in Languages

10 built-in extractors plus a generic file fallback (tracking LOC, SLOC, and size):

- **TypeScript / JavaScript** (`.ts`, `.tsx`, `.mts`, `.cts`, `.js`, `.jsx`, `.mjs`, `.cjs`) — workspace/`tsconfig`/`jsconfig` resolver
- **Rust** (`.rs`) — `Cargo.toml` workspace/crate/module resolver
- **Go** (`.go`) — `go.mod`/`go.work` resolver
- **Python** (`.py`) — `pyproject.toml` & relative/re-export resolver
- **Swift** (`.swift`) — `Package.swift` & `Sources/`/`Tests/` target resolver
- **Kotlin** (`.kt`, `.kts`) — Gradle/Maven & package/symbol resolver
- **Blood** (`.blood`) — `package.blood` & namespace/import resolver
- **Astro** (`.astro`) — frontmatter/script/component & workspace globstar resolver
- **SQL** (`.sql`) — psql `\i`/`\ir` & cross-file table/view/function reference resolver
- **Markdown** (`.md`, `.mdx`) — relative/root/wikilink & MDX import resolver

## Agent Setup

See [SKILL.md](SKILL.md) for concise instructions to give coding agents (`~/.claude/skills/dora/SKILL.md` or equivalent).

For hosts that explicitly require MCP over stdio:

```sh
claude mcp add --transport stdio dora -- dora mcp
```

Exposed MCP tools: `map`, `ls`, `inspect`, `refs`, `impact`, `path`, `health`.

## Performance

Typical macOS arm64 timings (warm OS page cache):

| Codebase | Files | Cold (`--no-cache`) | Warm |
| --- | ---: | ---: | ---: |
| 27-package TS monorepo (575k LOC) | 1,514 | ~60 ms | ~25 ms |
| 13-package TS monorepo | 1,269 | ~49 ms | ~20 ms |
| React Native / Expo app | 313 | ~19 ms | ~9 ms |
| TypeScript service repo | 225 | ~14 ms | ~7 ms |
| `dora` (self) | 117 | ~9 ms | ~5 ms |
| Rust workspace (5 crates) | 44 | ~9 ms | ~5 ms |

## Development

See [docs/adr/README.md](docs/adr/README.md) for core engineering principles and invariants.

```sh
blood check
blood lint
blood test
blood build -o dora
```

## License

MIT

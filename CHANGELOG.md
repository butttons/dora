# dora

## 3.1.0

### Highlights

- **Full 10-language extractor & resolver audit:** Every built-in language now has a dedicated, audited extractor and import/reference resolver wired into `resolve_project`, with binary cache bumped to `CACHE_VERSION = 4`.
  - **Kotlin:** New `kotlin_resolve.blood` supporting Gradle (`settings.gradle[.kts]`, `build.gradle[.kts]`) and Maven (`pom.xml`) multi-module projects, explicit/aliased/nested/wildcard imports without self-edges, plus improved extractor handling for constructor params, modifiers, `fun interface`, and anonymous objects.
  - **TypeScript / JavaScript:** Improved generic classes, anonymous `extends`, arrow-function scoping, false-arrow suppression, and external scoped packages alongside workspace scopes.
  - **Rust:** Workspace glob `members`, custom `[[bin]]`/`[[test]]` paths, `self::` local and `super::` main/lib resolution, and improved Rust extractor coverage.
  - **Go:** Nested `go.mod` modules, `go.work`, `replace` directives, relative paths, and package file preference (verified at 100.0% precision against `go list -json ./...` on `cli/cli`).
  - **Python:** Multi-target `from ... import` resolution, `pyproject.toml` source roots, `__init__.py` re-export tracing, and fixed raw-string escaped-quote lexing (100.0% top-level def recall against `ast.parse` on `pydantic`).
  - **Swift:** New `swift_resolve.blood` parsing `Package.swift` targets (including custom `path:`) and standard `Sources/`/`Tests/` layouts with reference-backed resolution, plus `Tests/` test-path detection and `.build`/`.swiftpm` directory skipping.
  - **Blood:** New `blood_resolve.blood` parsing `package.blood`, explicit `use` imports, and same-namespace cross-file reference edges, plus `needs`/`fails`, `type` aliases, and type-ref extraction.
  - **Astro:** Frontmatter/script/style/comment/dotted-tag extraction, workspace `**` globstar expansion, `/index.astro` resolution, `.jsonc` asset handling, and `astro:` built-in classification.
  - **SQL:** New `sql_resolve.blood` for psql `\i`/`\ir` includes and cross-file table/view/function reference edges, plus SQL backtick identifier lexing.
  - **Markdown / MDX:** New `md_resolve.blood` for relative/root/wikilink doc links and MDX `import`/`export` resolution via `ts_resolve`, with nested-fence and YAML frontmatter awareness.
- **Performance optimizations:** Language-gated resolver construction in `resolve_project`, fast-path `norm_path` byte scan, O(1) `Set<u64>` edge deduplication in `build_code_graph`, precomputed Kotlin module prefixes & per-file ref set reuse, zero-move warm-cache fast path in `load_or_refresh`, and empty-string fast path in binary cache decoding (-12% to -26% cold times on large OSS repos).
- **CI & regression testing:** Added 10-language polyglot end-to-end tests and maintainer-gated `/test` PR CI workflow reporting `ci/test` commit status.

## 3.0.0

### Major Changes

- **Pure Blood rewrite (`blood 0.0.19+`):** Rewrote `dora` from TypeScript/Bun/SCIP/SQLite/WASM Tree-sitter into a standalone ~2 MB native binary with zero runtime dependencies.
- **Zero-config operation:** No `dora init`, no `dora index`, no SCIP indexers, and no per-repo `.dora/` database. Graphs are built on demand and cached atomically under `$XDG_CACHE_HOME/dora/` (default `~/.cache/dora/`) with incremental mtime/size refresh.
- **10 built-in languages + fallback:** TypeScript/TSX, JavaScript/JSX, Rust, Go, Python, Swift, Kotlin, Blood, Astro, SQL, Markdown, plus a generic fallback extractor.
- **Workspace & monorepo import resolvers:** Native resolution for TS/JS (`tsconfig*.json` JSONC, `jsconfig.json`, `pnpm-workspace.yaml`, `package.json` `exports`/`workspaces`, barrel re-exports), Rust (`Cargo.toml`), Go (`go.mod`/`go.work`), and Python (`pyproject.toml`).
- **Streamlined CLI & MCP:** Core commands `map`, `ls`, `inspect`, `refs`, `impact` (`--diff`, `--base <ref>`), `changes [ref]`, `deps`, `path`, `docs [search <q>]`, `health` (`--cycles`, `--dead`, `--smells`, `--unresolved`), `status`, and `mcp` (JSON-RPC 2.0 over stdio), plus v2 compatibility aliases (`file`, `symbol`, `find`, `search`, `fn`, `class`, `rdeps`, `adventure`, `cycles`, `lost`, `smells`, `init`, `index`).
- **Distribution & output format (breaking):** Distributed as pre-built native GitHub Release binaries (`darwin-arm64`, `linux-x64`, `linux-arm64`) and `curl -fsSL https://dora-cli.dev/install.sh | sh` instead of npm `@butttons/dora`. Default output is compact terse text (replacing TOON); `--json` outputs the v3 JSON schema.

## 2.0.0

### New Commands

- `dora fn <path>` — list all functions in a file with cyclomatic complexity, LOC, parameter types, return type, async/export flags, and SCIP reference count. Sort by complexity, loc, or name. Filter by minimum complexity.
- `dora class <path>` — list all classes with inheritance, implemented interfaces, decorators, abstract flag, method list, and property count. Sort by name, method count, or total complexity.
- `dora smells <path>` — detect code smells: high cyclomatic complexity, long functions, too many parameters, god classes (too many methods), large classes (too many properties), and TODO/FIXME/HACK comments. All thresholds configurable.

### Enhancements

- `dora file` now includes per-file metrics (LOC, SLOC, comment lines, blank lines, function count, avg/max complexity) and a full function list when a tree-sitter grammar is available.
- `dora symbol` now enriches function and method results with cyclomatic complexity, parameter types, and return type from tree-sitter.
- `dora status` now reports grammar availability for every registered language instead of only the project's primary language.

### Tree-sitter Integration

- Grammar discovery checks project-local `node_modules`, global bun packages, and explicit paths in `.dora/config.json` under `treeSitter.grammars`.
- TypeScript, TSX, JavaScript, and JSX supported out of the box. Additional languages can be added by implementing a query module and registering it.
- Parser WASM is initialized once per process. Language grammars are cached after first load. Global node_modules path is resolved once and cached.
- A tree-sitter cookbook recipe (`dora cookbook show tree-sitter`) covers workflows, complexity thresholds, and pre-refactor checklists.

### Bug Fixes

- Nullish coalescing (`??`) was not counted in cyclomatic complexity. The operator is a `binary_expression` node in tree-sitter, not a standalone node type.
- `bun.lock` (text format, Bun 1.1+) was not recognized by workspace detection. Only `bun.lockb` was checked, causing wrong `scip-typescript` flags for newer Bun projects.
- TODO comment scanning in `dora smells` missed markers inside multi-line block comments.
- `dora fn` and `dora class` silently fell back to the default sort on unrecognized `--sort` values instead of throwing an error.
- Absolute paths in tree-sitter commands were built with string interpolation instead of `path.resolve`, which is fragile on Windows and with trailing slashes.

## 1.7.0

### Minor Changes

- Default output format is now TOON (Token-Oriented Object Notation) for reduced token usage
- Add global `--json` flag to all commands for JSON output
- Add npm publishing to release workflow

### Patch Changes

- Fix agents readme file link in docs website

## 1.6.1

### Patch Changes

- Add `agent-setup` cookbook recipe with setup instructions for Claude Code, pi, OpenCode, Cursor, Windsurf, and MCP
- Add pi integration guide to AGENTS documentation with project-local extensions and plan mode support
- Rename AGENTS.md to AGENTS.README.md for clarity
- Update docs site with pi references and agent-setup cookbook tips
- Add missing languages as valid options for `dora init`

## 1.6.0

### Minor Changes

- Add MCP (Model Context Protocol) server via `dora mcp` command
- All 29 dora commands available as MCP tools for AI assistants
- Simple setup for Claude Code: `claude mcp add --transport stdio dora -- dora mcp`
- Add Zod schema validation for all command results
- Refactor type system with dedicated `src/schemas/` directory

### Patch Changes

- Fix TypeScript strict mode errors across codebase
- Add type checking to CI workflow
- Standardize command output patterns for better consistency

## 1.5.0

### Patch Changes

- Fix TypeScript strict errors.

## 1.4.6

### Patch Changes

- Fix indexer crash: update convertToDatabase call to use object parameters instead of positional arguments
- Fix database lock error during full rebuild by closing existing connections and removing database file before reindexing

## 1.4.5

### Patch Changes

- Add `--language` flag to `dora init` for explicit language specification (typescript, javascript, python, rust, go, java)
- Optimize document processing performance and fix `--ignore` flag handling
- Refactor multi-parameter functions to use object parameters for better readability and maintainability

## 1.4.4

### Patch Changes

- Fix package manager detection to check for bun, pnpm, and yarn lock files before defaulting to npm
- Fix Rust indexing command to include required path argument. Thanks @dkmnx! (#4, fixes #3)
- Fix cookbook command syntax in documentation
- Add installation instructions to llm.txt documentation

## 1.4.3

### Patch Changes

- Fix template files not found when using `dora init`

## 1.4.2

### Patch Changes

- Update all documentation to use new cookbook subcommand syntax (`dora cookbook show`)

## 1.4.1

### Patch Changes

- Add `--ignore <pattern>` flag to `dora index` for excluding files via glob patterns (can be repeated)
- Add optional `ignore` field in `.dora/config.json` for persistent ignore patterns
- Document custom cookbook feature: users can add recipes in `.dora/cookbooks/` directory
- Fix UNIQUE constraint violation during batch processing when multiple SCIP documents reference same file path
- Add test coverage for converter and batch processing edge cases

## 1.4.0

### Minor Changes

- Refactor `dora cookbook` to use subcommands for better UX:
  - `dora cookbook list` - List all available recipes
  - `dora cookbook show [recipe]` - Show a specific recipe or index
  - Add `--format` flag supporting `json` (default) and `markdown` output
- Cookbook files now read from `.dora/cookbook/` for customization
- Cookbook templates automatically copied during `dora init`

## 1.3.1

### Patch Changes

- Add comprehensive cookbook system with 4 thoroughly tested recipes:
  - **quickstart** - Complete walkthrough exploring a codebase from scratch
  - **methods** - Finding class methods with 5 SQL patterns
  - **references** - Tracking symbol usage with 6 SQL patterns
  - **exports** - Finding exported symbols vs internal symbols
- All cookbook recipes now include real examples tested on dora's own codebase

## 1.3.0

### Minor Changes

- **BREAKING**: Remove `dora docs find` command (redundant with `documented_in` field in symbol/file commands)
- Add `dora docs` list command to show all documentation files
- Add `--type` flag to filter docs by md/txt
- Improve `dora symbol` and `dora file` to show `documented_in` field
- Fix `dora docs show` to filter out empty symbol names

## 1.2.2

### Patch Changes

- Simplified documentation indexing to support only Markdown (.md) and plain text (.txt) files

## 1.2.1

### Patch Changes

- Update formatting and documentation

## 1.2.0

### Minor Changes

- Added document-to-document references.

## 1.1.0

### Minor Changes

- Add documentation indexing and search capabilities
- New `dora docs` commands: find, search, show
- Index documentation files (.md, .txt) with symbol and file reference tracking
- Integrate documentation stats into `dora status`, `dora symbol`, and `dora file` commands
- Add file scanner with .gitignore support for document processing
- Support incremental document processing for faster reindexing

## 1.0.0

### Major Changes

- Initial release of dora CLI
- Core commands: init, index, status, map, file, symbol, deps, rdeps
- SCIP protobuf parsing with optimized SQLite storage
- Architecture analysis commands: cycles, coupling, complexity
- Symbol search and reference tracking

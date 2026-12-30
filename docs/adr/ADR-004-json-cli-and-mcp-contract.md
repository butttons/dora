# ADR-004: JSON CLI and MCP Contract

- **Status:** Accepted
- **Invariants:** `CLI-01`, `CLI-02`

## Context

Dora is consumed by humans, shell scripts, and coding agents via both CLI flags (`--json`) and the stdio JSON-RPC 2.0 MCP server (`dora mcp`). Downstream callers parse stdout/stderr strictly and rely on stable exit codes and error shapes.

## Decision

1. With `--json`, successful CLI commands emit valid, single-object JSON to stdout and exit with code `0`; text-mode formatting remains reserved for default (non-`--json`) invocations.
2. CLI errors are written to stderr as `{"error":"..."}` with exit code `1` and no unescaped partial output mixed into JSON stdout.
3. `dora mcp` speaks newline-delimited JSON-RPC 2.0 over stdio, exposes the documented tools (`map`, `ls`, `inspect`, `refs`, `impact`, `path`, `health`), and returns structured JSON-RPC error objects for malformed requests or unknown tools/methods without crashing.

## Invariants

- **`CLI-01` (Valid JSON & structured error contract):** Every core CLI command invoked with `--json` emits parseable JSON on stdout with exit code `0`, and error paths emit `{"error":"..."}` on stderr with exit code `1`.
- **`CLI-02` (MCP JSON-RPC protocol stability):** `dora mcp` handles `initialize`, `tools/list`, valid `tools/call`, and invalid request/tool cases with valid JSON-RPC 2.0 responses and matching IDs.

## Verification

- `src/invariants_cache_cli_tests.blood` exercises `CLI-01` and `CLI-02` via `blood test`.
- Complements the existing 130 `blood test` unit, v3.2, and e2e tests in `src/*_tests.blood` (including `src/e2e_tests.blood`).

## Consequences

- New CLI commands and MCP tools must ship with `--json` schema stability and structured error handling before release.
- Breaking changes to JSON fields or MCP tool names require updating tests and documenting the contract change.

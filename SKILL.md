---
name: dora
description: Use dora v3 CLI for fast codebase maps, symbol/file inspection, references, blast-radius impact, dependencies, paths, and health checks before reading files or grepping blindly.
---

# dora v3

Zero-config codebase graph CLI (`~/.local/bin/dora`, ~5–35 ms warm) with built-in import resolution across all 10 languages (TS/JS, Rust, Go, Python, Kotlin, Swift, Blood, Astro, SQL, Markdown/MDX). Prefer `dora` over broad `grep`/`find` when orienting in a repo or tracing changes.

## Core workflow

1. **Orient first:** `dora map` (or `dora map --root <dir>`) for languages, packages, entrypoints, and hub files.
2. **Browse structure:** `dora ls [dir]` for symbol, dep, and reverse-dep counts.
3. **Inspect target:** `dora inspect <file|symbol>` for definitions and 1-hop context.
4. **Trace callers & refs:** `dora refs <symbol>` (splits exact vs likely, prod vs test).
5. **Check blast radius before editing:** `dora impact <file|symbol>`, `dora impact --diff`, or `dora changes [ref]`.
6. **Trace imports:** `dora deps <file> --depth N` and `dora path <from> <to>`.
7. **Search project docs:** `dora docs [search <q>]` to list or search indexed markdown docs.
8. **Audit health:** `dora health --cycles | --dead | --smells | --unresolved`.
9. **Cache stats:** `dora status` (add `--no-cache` only to force a full cold rebuild).

## Flags

- `--json` for structured output (default is compact text)
- `--limit N` to cap list output (default `25`)
- `--depth N` for `deps` / `impact` traversal
- `--root DIR` when querying outside cwd

## Rules

- Do not assume `.dora/` exists; v3 caches automatically in `~/.cache/dora/`.
- Treat `exact` refs as import-verified and `likely` refs as name matches to confirm.
- Use `dora mcp` only when a host explicitly configures MCP over stdio.

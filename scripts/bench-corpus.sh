#!/usr/bin/env bash
set -euo pipefail

DORA_BIN="${1:-dora}"
CORPUS_DIR="${CORPUS_DIR:-/tmp/dora-corpus}"
CACHE_TMP="$(mktemp -d "${TMPDIR:-/tmp}/dora-bench-cache.XXXXXX")"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

cleanup() {
    rm -rf "$CACHE_TMP"
}
trap cleanup EXIT

if ! command -v "$DORA_BIN" >/dev/null 2>&1 && [ ! -x "$DORA_BIN" ]; then
    echo "error: dora binary not found or not executable: $DORA_BIN" >&2
    exit 1
fi
DORA_ABS="$(command -v "$DORA_BIN" 2>/dev/null || realpath "$DORA_BIN")"

mkdir -p "$CORPUS_DIR"

REPOS=(
    "ktorio/ktor|Kotlin"
    "trpc/trpc|TypeScript"
    "cli/cli|Go"
    "tokio-rs/axum|Rust"
    "pydantic/pydantic|Python"
    "withastro/docs|Astro+MD"
    "apple/swift-argument-parser|Swift"
    ".|Blood"
)

printf "| %-31s | %-10s | %6s | %7s | %7s | %6s | %7s | %7s | %7s |\n" \
    "Repo" "Lang" "Files" "Edges" "Res %" "Dead" "Cold ms" "Warm ms" "Crashes"
printf "|-%-31s-|-%-10s-|-%6s-|-%7s-|-%7s-|-%6s-|-%7s-|-%7s-|-%7s-|\n" \
    "-------------------------------" "----------" "------" "-------" "-------" "------" "-------" "-------" "-------"

total_crashes=0

for entry in "${REPOS[@]}"; do
    slug="${entry%%|*}"
    lang="${entry##*|}"
    if [ "$slug" = "." ]; then
        target="$REPO_ROOT"
        label="dora (self)"
    else
        name="${slug##*/}"
        target="$CORPUS_DIR/$name"
        label="$slug"
        if [ ! -d "$target/.git" ]; then
            git clone --depth 1 --quiet "https://github.com/${slug}.git" "$target"
        fi
    fi

    cold_file="$CACHE_TMP/cold.json"
    warm_file="$CACHE_TMP/warm.json"
    dead_file="$CACHE_TMP/dead.json"
    : > "$cold_file"
    : > "$warm_file"
    : > "$dead_file"
    crashes=0

    cold_start="$(python3 -c 'import time; print(int(time.perf_counter_ns()))')"
    if ! (cd "$target" && XDG_CACHE_HOME="$CACHE_TMP" "$DORA_ABS" status --json --no-cache >"$cold_file" 2>/dev/null); then
        crashes=$((crashes + 1))
    fi
    cold_end="$(python3 -c 'import time; print(int(time.perf_counter_ns()))')"
    cold_ms="$(( (cold_end - cold_start) / 1000000 ))"

    warm_start="$(python3 -c 'import time; print(int(time.perf_counter_ns()))')"
    if ! (cd "$target" && XDG_CACHE_HOME="$CACHE_TMP" "$DORA_ABS" status --json >"$warm_file" 2>/dev/null); then
        crashes=$((crashes + 1))
    fi
    warm_end="$(python3 -c 'import time; print(int(time.perf_counter_ns()))')"
    warm_ms="$(( (warm_end - warm_start) / 1000000 ))"

    if ! (cd "$target" && XDG_CACHE_HOME="$CACHE_TMP" "$DORA_ABS" health --dead --json >"$dead_file" 2>/dev/null); then
        crashes=$((crashes + 1))
    fi

    metrics="$(python3 - "$warm_file" "$dead_file" <<'PY'
import json, sys
s_path, d_path = sys.argv[1], sys.argv[2]
files = edges = 0
res_pct = 0.0
dead = 0
with open(s_path) as fh:
    s_raw = fh.read().strip()
with open(d_path) as fh:
    d_raw = fh.read().strip()
if s_raw:
    s = json.loads(s_raw)
    files = s.get("files", 0)
    edges = s.get("edges", 0)
    it = s.get("internal_total", 0)
    ir = s.get("internal_resolved", 0)
    if it > 0:
        res_pct = (ir * 100.0) / it
    elif "unresolved_pct" in s:
        res_pct = 100.0 - float(s.get("unresolved_pct", 0.0))
if d_raw:
    d = json.loads(d_raw)
    dead = len(d.get("dead", []))
print(f"{files} {edges} {res_pct:.1f} {dead}")
PY
)"
    read -r files edges res_pct dead <<< "$metrics"
    total_crashes=$((total_crashes + crashes))

    printf "| %-31s | %-10s | %6s | %7s | %6s%% | %6s | %7s | %7s | %7s |\n" \
        "$label" "$lang" "$files" "$edges" "$res_pct" "$dead" "$cold_ms" "$warm_ms" "$crashes"
done

if [ "$total_crashes" -ne 0 ]; then
    echo "benchmark finished with $total_crashes crash(es)" >&2
    exit 1
fi

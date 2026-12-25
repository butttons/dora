#!/bin/sh
set -eu

REPO="butttons/dora"
INSTALL_DIR="${DORA_INSTALL_DIR:-$HOME/.local/bin}"

detect_asset() {
  os="$(uname -s)"
  arch="$(uname -m)"

  case "$os" in
    Darwin)
      case "$arch" in
        arm64|aarch64) printf '%s' "dora-darwin-arm64" ;;
        *)
          printf 'error: unsupported macOS architecture: %s\n' "$arch" >&2
          printf 'Build from source instead: https://github.com/%s#build-from-source\n' "$REPO" >&2
          exit 1
          ;;
      esac
      ;;
    Linux)
      case "$arch" in
        x86_64|amd64) printf '%s' "dora-linux-x64" ;;
        aarch64|arm64) printf '%s' "dora-linux-arm64" ;;
        *)
          printf 'error: unsupported Linux architecture: %s\n' "$arch" >&2
          printf 'Build from source instead: https://github.com/%s#build-from-source\n' "$REPO" >&2
          exit 1
          ;;
      esac
      ;;
    *)
      printf 'error: unsupported OS: %s\n' "$os" >&2
      printf 'Build from source instead: https://github.com/%s#build-from-source\n' "$REPO" >&2
      exit 1
      ;;
  esac
}

asset="$(detect_asset)"
if [ -n "${DORA_VERSION:-}" ] && [ "$DORA_VERSION" != "latest" ]; then
  case "$DORA_VERSION" in
    v*) tag="$DORA_VERSION" ;;
    *) tag="v${DORA_VERSION}" ;;
  esac
  url="https://github.com/${REPO}/releases/download/${tag}/${asset}"
else
  url="https://github.com/${REPO}/releases/latest/download/${asset}"
fi

mkdir -p "$INSTALL_DIR"
tmp_file="${INSTALL_DIR}/.dora.tmp.$$"
trap 'rm -f "$tmp_file"' EXIT INT TERM

printf 'Downloading %s...\n' "$asset"
curl -fsSL "$url" -o "$tmp_file"
chmod +x "$tmp_file"
mv "$tmp_file" "${INSTALL_DIR}/dora"
trap - EXIT INT TERM

printf 'Installed dora to %s/dora\n' "$INSTALL_DIR"

case ":${PATH}:" in
  *":${INSTALL_DIR}:"*) ;;
  *)
    printf '\nAdd %s to your PATH to run dora directly:\n' "$INSTALL_DIR"
    printf '  export PATH="%s:$PATH"\n' "$INSTALL_DIR"
    ;;
esac

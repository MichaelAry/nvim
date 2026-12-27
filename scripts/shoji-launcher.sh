#!/usr/bin/env bash
# User-local launcher that runs the isolated shoji browser container.
# Used by the Neovim integration (--embed) and can also be called directly.
set -euo pipefail

IMAGE="${SHOJI_IMAGE:-shoji:0.4.0}"
DOCKER="${SHOJI_DOCKER:-docker}"

if ! command -v "$DOCKER" >/dev/null 2>&1; then
  echo "shoji: docker executable not found" >&2
  exit 127
fi

if ! "$DOCKER" image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "shoji: container image '$IMAGE' is missing; build it from scripts/shoji-container/Dockerfile" >&2
  exit 127
fi

mode="terminal"
for arg in "$@"; do
  case "$arg" in
    --embed) mode="embed" ;;
    --headless) mode="headless" ;;
    ctl) mode="ctl" ;;
  esac
done

common=(
  --rm
  --cap-drop ALL
  --security-opt no-new-privileges
  --pids-limit 512
  --memory 2g
  -e HOME=/tmp
  -e XDG_CACHE_HOME=/tmp/cache
  -e XDG_CONFIG_HOME=/tmp/config
)

if [ "$mode" = "embed" ]; then
  # Neovim receives frames inline (stdout is the JSON protocol pipe).
  common+=(-i -e SHOJI_FRAMES=inline)
  if [ -t 0 ] && [ -t 1 ]; then
    common+=()
  fi
else
  if [ -t 0 ] && [ -t 1 ]; then
    common+=(-it)
  else
    common+=(-i)
  fi
fi

# Locate the final positional target (all options precede the target in shoji's CLI).
target=""
if [ "$#" -gt 0 ]; then
  target="${!#}"
fi

offline=0
network_args=()
mount_args=()
run_args=("$@")
cleanup_dir=""

case "$target" in
  http://localhost*|https://localhost*|http://127.0.0.1*|https://127.0.0.1*|http://\[::1\]*|https://\[::1\]*|localhost:*|127.0.0.1:*|\[::1\]:*)
    if [ "$mode" != "ctl" ]; then
      network_args=(--network host)
    fi
    ;;
esac

for arg in "$@"; do
  if [ "$arg" = "--offline" ]; then
    offline=1
  fi
done

if [ "$offline" = "1" ] && [ -n "$target" ]; then
  if [[ "$target" != /* ]]; then
    target="$(cd "$(dirname -- "$target")" && pwd)/$(basename -- "$target")"
  fi
  if [ ! -f "$target" ]; then
    echo "shoji: local file not found: $target" >&2
    exit 2
  fi
  dir="$(dirname -- "$target")"
  base="$(basename -- "$target")"
  # Mount only the document's directory read-only. If the file sits directly
  # in $HOME (or a broad parent), copy just that file to a temporary directory.
  if [ "$dir" = "$HOME" ] || [ "$dir" = "/" ] || [ "$dir" = "/home" ] || [ "$dir" = "$(dirname -- "$HOME")" ]; then
    cleanup_dir="$(mktemp -d "${TMPDIR:-/tmp}/shoji-page.XXXXXX")"
    cp -- "$target" "$cleanup_dir/$base"
    chmod 644 "$cleanup_dir/$base"
    mount_args=(-v "$cleanup_dir:/work:ro")
  else
    mount_args=(-v "$dir:/work:ro")
  fi
  network_args=(--network none)
  # Rewrite the target argument to its in-container path.
  last_index=$(($# - 1))
  run_args=("${@:1:$last_index}" "/work/$base")
fi

status=0
"$DOCKER" run "${common[@]}" "${network_args[@]}" "${mount_args[@]}" "$IMAGE" "${run_args[@]}" || status=$?
if [ -n "$cleanup_dir" ]; then
  rm -rf -- "$cleanup_dir"
fi
exit "$status"

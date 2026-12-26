#!/usr/bin/env bash
# Install or update this Neovim configuration on a machine.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="full"
DRY_RUN=0
ASSUME_YES=0
SKIP_MASON=0
TARGET="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

usage() {
  cat <<'EOF'
Usage: scripts/install.sh [options]

Options:
  --profile NAME   minimal | web | systems | backend | full (default: full)
  --target DIR     Target Neovim config directory (default: ~/.config/nvim)
  --dry-run        Print actions without copying or running Neovim
  --yes            Do not ask for confirmation
  --skip-mason     Do not run MasonToolsInstallSync after installing
  -h, --help       Show this help

The script never installs system packages automatically. Missing system tools are
reported so they can be installed with the distribution package manager.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile) PROFILE="${2:-}"; shift 2 ;;
    --target) TARGET="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --yes|-y) ASSUME_YES=1; shift ;;
    --skip-mason) SKIP_MASON=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

case "$PROFILE" in
  minimal|web|systems|backend|full) ;;
  *) echo "Invalid profile: $PROFILE" >&2; exit 2 ;;
esac

say() { printf '%s\n' "$*"; }
warn() { printf 'WARN: %s\n' "$*" >&2; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '[dry-run] %s\n' "$*"
  else
    "$@"
  fi
}
confirm() {
  if [[ "$ASSUME_YES" -eq 1 ]]; then return 0; fi
  read -r -p "$1 [y/N] " answer
  [[ "$answer" =~ ^[Yy]$ ]]
}

check_command() {
  local name="$1" required="${2:-optional}" path
  if path="$(command -v "$name" 2>/dev/null)"; then
    say "  [ok] $name — $path"
  elif [[ "$required" == "required" ]]; then
    warn "  [missing] $name (required)"
    MISSING_REQUIRED=1
  else
    warn "  [missing] $name (optional)"
  fi
}

MISSING_REQUIRED=0
say "Checking environment..."
command -v nvim >/dev/null 2>&1 || { warn "Neovim not found"; MISSING_REQUIRED=1; }
if command -v nvim >/dev/null 2>&1; then
  NVIM_VERSION="$(nvim --headless -u NONE -c 'lua io.write(vim.version().major .. "." .. vim.version().minor)' -c 'qa!' 2>/dev/null | tr -d '\r')"
  NVIM_MAJOR="${NVIM_VERSION%%.*}"
  NVIM_MINOR="${NVIM_VERSION#*.}"
  NVIM_MINOR="${NVIM_MINOR%%.*}"
  if [[ "${NVIM_MAJOR:-0}" -lt 0 || ( "${NVIM_MAJOR:-0}" -eq 0 && "${NVIM_MINOR:-0}" -lt 12 ) ]]; then
    warn "Neovim $NVIM_VERSION is too old; Neovim >= 0.12 is required by the pinned treesitter branch"
    MISSING_REQUIRED=1
  else
    say "  [ok] Neovim $NVIM_VERSION"
  fi
fi
check_command git required
check_command curl required
check_command tar required
check_command cc optional
check_command rg optional
check_command node optional
check_command npm optional
check_command python3 optional
check_command go optional
check_command cargo optional
check_command javac optional
check_command dotnet optional
check_command pdflatex optional
check_command sqlite3 optional

if [[ "$MISSING_REQUIRED" -eq 1 ]]; then
  die "Install the required tools above and run the script again. The script does not install system packages automatically."
fi

say "Source:  $ROOT"
say "Target:  $TARGET"
say "Profile: $PROFILE"

if [[ "$ROOT" == "$TARGET" ]]; then
  say "Already running from the target configuration directory; skipping copy."
else
  if [[ -e "$TARGET" && -n "$(ls -A "$TARGET" 2>/dev/null || true)" ]]; then
    BACKUP_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/nvim/config-backups"
    BACKUP_FILE="$BACKUP_DIR/install-$(date +%Y%m%d-%H%M%S).tar.gz"
    say "Existing configuration will be archived to $BACKUP_FILE"
    if confirm "Back up and install into $TARGET?"; then
      run mkdir -p "$BACKUP_DIR"
      run tar -czf "$BACKUP_FILE" -C "$TARGET" .
    else
      say "Aborted."; exit 0
    fi
  fi
  run mkdir -p "$TARGET"
  # Copy the configuration while preserving local git metadata if present.
  if [[ "$DRY_RUN" -eq 1 ]]; then
    say "[dry-run] copy $ROOT/. -> $TARGET/"
  else
    tar -cf - -C "$ROOT" --exclude='./KEYMAPS.generated.md' . | tar -xf - -C "$TARGET"
  fi
fi

if confirm "Install/restore plugins and Mason tools for profile '$PROFILE' now?"; then
  run env NVIM_PROFILE="$PROFILE" nvim --headless "+Lazy! restore" "+qa!"
  if [[ "$SKIP_MASON" -eq 0 ]]; then
    run env NVIM_PROFILE="$PROFILE" nvim --headless "+MasonToolsInstallSync" "+qa!"
  fi
  say "Done. Start Neovim and run :ConfigHealth to verify the environment."
else
  say "Copy complete. Start Neovim and run :Lazy restore and :MasonToolsInstall."
fi

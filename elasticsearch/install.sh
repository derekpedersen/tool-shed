#!/usr/bin/env bash

# ============================================================
# elasticsearch install
# ============================================================
#
# Purpose:
#   Install elasticsearch independently without central module controllers.
# ============================================================

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"
# Stand-alone bootstrap
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap elasticsearch/install.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/elasticsearch/install.sh" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: elasticsearch/install.sh was not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/elasticsearch/install.sh" "$@"
  rc=$?
  rm -rf "$tmpdir"
  exit "$rc"
fi
source "$SCRIPT_DIR/../.modules/platform.sh"

DRY_RUN="${DRY_RUN:-false}"
VERBOSE="${TOOL_SHED_VERBOSE:-false}"
for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --verbose|-v) VERBOSE=true ;;
    --help|-h) echo "Usage: bash elasticsearch/install.sh [--dry-run] [--verbose]"; exit 0 ;;
  esac
done

if [[ "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would install elasticsearch"
else
  found=false
  while IFS=$'\t' read -r manager package source; do
    case "$MODULE_PLATFORM:$manager" in
      mac:brew-formula)
        if brew list --versions "$package" >/dev/null 2>&1; then found=true; echo "elasticsearch is already installed."; break
        else HOMEBREW_NO_AUTO_UPDATE=1 brew install "$package" && found=true; break; fi
        ;;
      mac:brew-cask)
        if brew list --cask --versions "$package" >/dev/null 2>&1; then found=true; echo "elasticsearch is already installed."; break
        else HOMEBREW_NO_AUTO_UPDATE=1 brew install --cask "$package" && found=true; break; fi
        ;;
      linux:apt)
        if dpkg -s "$package" >/dev/null 2>&1 || command -v elasticsearch >/dev/null 2>&1; then found=true; echo "elasticsearch is already installed."; break
        else if [[ "$(id -u)" == 0 ]]; then apt-get install -y "$package"; else sudo apt-get install -y "$package"; fi && found=true; break; fi
        ;;
      windows:winget|windows:winget-store)
        if winget list --exact --id "$package" >/dev/null 2>&1 || command -v elasticsearch >/dev/null 2>&1; then found=true; echo "elasticsearch is already installed."; break
        else winget install --exact --id "$package" --silent --disable-interactivity --accept-source-agreements --accept-package-agreements && found=true; break; fi
        ;;
    esac
  done < <(tool_package_specs elasticsearch)
  [[ "$found" == true ]] || { echo "No package-manager install mapping for elasticsearch on $MODULE_PLATFORM." >&2; exit 3; }
fi

if [[ "$DRY_RUN" != true ]] && catalog_tool_present elasticsearch; then
  PYTHON_PACKAGE_PROFILE="${PYTHON_PACKAGE_PROFILE:-full}" GO_PACKAGE_PROFILE="${GO_PACKAGE_PROFILE:-full}" NODE_PACKAGE_PROFILE="${NODE_PACKAGE_PROFILE:-full}" tool_state_record elasticsearch || true
fi

#!/usr/bin/env bash

# ============================================================
# elasticsearch uninstall
# ============================================================
#
# Purpose:
#   Uninstall elasticsearch independently without central module controllers.
# ============================================================

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"
# Stand-alone bootstrap
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap elasticsearch/uninstall.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/elasticsearch/uninstall.sh" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: elasticsearch/uninstall.sh was not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/elasticsearch/uninstall.sh" "$@"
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
    --help|-h) echo "Usage: bash elasticsearch/uninstall.sh [--dry-run] [--verbose]"; exit 0 ;;
  esac
done

if [[ "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would uninstall elasticsearch"
else
  found=false
  while IFS=$'\t' read -r manager package source; do
    case "$MODULE_PLATFORM:$manager" in
      mac:brew-formula) brew uninstall --force "$package" 2>/dev/null && found=true || true ;;
      mac:brew-cask) brew uninstall --cask --force "$package" 2>/dev/null && found=true || true ;;
      linux:apt)
        if dpkg -s "$package" >/dev/null 2>&1; then if [[ "$(id -u)" == 0 ]]; then apt-get purge -y "$package"; else sudo apt-get purge -y "$package"; fi; found=true; fi
        ;;
      windows:winget|windows:winget-store) winget uninstall --exact --id "$package" --silent --disable-interactivity 2>/dev/null && found=true || true ;;
    esac
  done < <(tool_package_specs elasticsearch)
fi

if [[ "$DRY_RUN" != true ]] && ! catalog_tool_present elasticsearch; then
  tool_state_remove elasticsearch || true
fi

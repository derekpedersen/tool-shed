#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Tool uninstaller (shell runtime)
# ============================================================
#
# Purpose:
#   Uninstall explicit tools or bundles through standalone module scripts.
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
MODULES_DIR="$REPO_ROOT/.modules"

source "$MODULES_DIR/common.sh"
source "$MODULES_DIR/state.sh"

usage() {
  echo "Usage: bash .scripts/uninstall.sh [BUNDLE|TOOL ...] [--dry-run] [--verbose]"
}

DRY_RUN=false
VERBOSE=false
args=()
for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --verbose|-v) VERBOSE=true ;;
    --help|-h) usage; exit 0 ;;
    *) args+=("$arg") ;;
  esac
done

if [[ ${#args[@]} -eq 0 ]]; then
  echo "An explicit uninstall target is required for non-interactive runs." >&2
  usage >&2
  exit 2
fi

TARGET_LIST=()
while IFS= read -r target; do
  [[ -n "$target" ]] && TARGET_LIST+=("$target")
done < <(resolve_target_tools "${args[@]}")

failures=0
for tool in "${TARGET_LIST[@]}"; do
  module="$REPO_ROOT/$tool/uninstall.sh"
  if [[ ! -f "$module" ]]; then
    echo "Missing module uninstaller: $module" >&2
    failures=$((failures + 1))
    continue
  fi
  if ! DRY_RUN="$DRY_RUN" TOOL_SHED_VERBOSE="$VERBOSE" bash "$module"; then
    echo "Module uninstall failed: $tool" >&2
    failures=$((failures + 1))
  fi
done

[[ $failures -eq 0 ]] || { echo "Uninstall finished with $failures failure(s)." >&2; exit 1; }
echo "Uninstall complete for: ${TARGET_LIST[*]}"

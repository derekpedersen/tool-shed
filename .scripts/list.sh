#!/usr/bin/env bash

# ============================================================
# Tool inventory (shell runtime)
# ============================================================
#
# Purpose:
#   List installed tools and managed state through .modules only.
# ============================================================

set -euo pipefail

SCRIPT_PATH="${BASH_SOURCE:-$0}"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" 2>/dev/null && pwd || pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." 2>/dev/null && pwd || pwd)"
MODULES_DIR="$REPO_ROOT/.modules"

if [[ ! -f "$MODULES_DIR/catalog.sh" || ! -f "$MODULES_DIR/state.sh" ]]; then
  source "$SCRIPT_DIR/common.sh"
  tool_shed_require_not_bootstrapped
  tool_shed_bootstrap_script "list.sh" "$@"
  exit $?
fi

source "$MODULES_DIR/catalog.sh"
source "$MODULES_DIR/state.sh"

usage() {
  echo "Usage: bash .scripts/list.sh [BUNDLE|TOOL ...]"
}

targets=()
show_help=false
for arg in "$@"; do
  case "$arg" in
    --help|-h) show_help=true ;;
    --list) ;;
    -*) echo "Unsupported list option: $arg" >&2; exit 2 ;;
    *) targets+=("$arg") ;;
  esac
done

$show_help && { usage; exit 0; }

selected=("${ALL_TOOLS[@]}")
if (( ${#targets[@]} > 0)); then
  selected=()
  while IFS= read -r tool; do
    [[ -n "$tool" ]] && selected+=("$tool")
  done < <(catalog_resolve_targets "${targets[@]}")
fi

printf '%-18s %-42s %s\n' TOOL VERSION MANAGEMENT
printf '%-18s %-42s %s\n' '------------------' '------------------------------------------' '----------------'
listed=0
for tool in "${selected[@]}"; do
  case "$tool" in
    identity|git-config|git-signing|ssh-key)
      printf '%-18s %-42s %s\n' "$tool" "not applicable" "configuration only"
      listed=$((listed + 1))
      continue
      ;;
  esac
  catalog_tool_present "$tool" || continue
  version="$(catalog_tool_installed_version "$tool" 2>/dev/null || true)"
  [[ -n "$version" ]] || version=unknown
  management=unmanaged
  tool_state_has "$tool" && management=managed
  printf '%-18s %-42.42s %s\n' "$tool" "$version" "$management"
  listed=$((listed + 1))
done

(( listed > 0 )) || echo "No supported installed tools detected for the requested targets."

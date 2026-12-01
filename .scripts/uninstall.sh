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
  echo "Usage: bash .scripts/uninstall.sh [BUNDLE|TOOL ...] [options]"
  echo "  --dry-run, -n       Preview changes without uninstalling"
  echo "  --verbose, -v       Stream command output from current operation"
  echo "  --color MODE        Color output: auto|always|never"
  echo "  --progress MODE     Progress display: auto|on|off"
}

DRY_RUN=false
VERBOSE=false
color_mode="auto"
progress_mode="auto"
args=()
argv=("$@")
index=0
while (( index < ${#argv[@]} )); do
  arg="${argv[$index]}"
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --verbose|-v) VERBOSE=true ;;
    --color)
      index=$((index + 1))
      (( index < ${#argv[@]} )) || { echo "Missing value for --color" >&2; usage >&2; exit 2; }
      color_mode="${argv[$index]}"
      ;;
    --color=*) color_mode="${arg#--color=}" ;;
    --progress)
      index=$((index + 1))
      (( index < ${#argv[@]} )) || { echo "Missing value for --progress" >&2; usage >&2; exit 2; }
      progress_mode="${argv[$index]}"
      ;;
    --progress=*) progress_mode="${arg#--progress=}" ;;
    --help|-h) usage; exit 0 ;;
    -*) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
    *) args+=("$arg") ;;
  esac
  index=$((index + 1))
done

case "$color_mode" in auto|always|never) ;; *) echo "Invalid --color mode: $color_mode" >&2; usage >&2; exit 2 ;; esac
case "$progress_mode" in auto|on|off) ;; *) echo "Invalid --progress mode: $progress_mode" >&2; usage >&2; exit 2 ;; esac

export TOOL_SHED_PROGRESS="$progress_mode"
tool_shed_set_verbose "$VERBOSE"
tool_shed_set_color_mode "$color_mode"
tool_shed_color_init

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
tool_shed_progress_init "uninstall" "${#TARGET_LIST[@]}"
for tool in "${TARGET_LIST[@]}"; do
  tool_shed_progress_start_tool "$tool" 1
  tool_shed_print_status info "==> $tool"
  module="$REPO_ROOT/$tool/uninstall.sh"
  if [[ ! -f "$module" ]]; then
    tool_shed_print_status error "Missing module uninstaller: $module"
    failures=$((failures + 1))
    tool_shed_progress_finish_tool
    continue
  fi
  if ! tool_shed_run_with_output_mode env DRY_RUN="$DRY_RUN" TOOL_SHED_VERBOSE="${TOOL_SHED_VERBOSE:-0}" TOOL_SHED_PROGRESS="${TOOL_SHED_PROGRESS:-auto}" TOOL_SHED_COLOR="${TOOL_SHED_COLOR:-auto}" bash "$module"; then
    tool_shed_print_status error "Module uninstall failed: $tool"
    failures=$((failures + 1))
  else
    tool_shed_print_status success "Completed: $tool"
  fi
  tool_shed_progress_finish_tool
done

tool_shed_progress_finish

[[ $failures -eq 0 ]] || { tool_shed_print_status error "Uninstall finished with $failures failure(s)."; exit 1; }
tool_shed_print_status success "Uninstall complete for: ${TARGET_LIST[*]}"

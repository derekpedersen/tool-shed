#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Managed tool updater (shell runtime)
# ============================================================
#
# Purpose:
#   Update installed tools and bundles through recorded sources.
#
# Notes:
#   No targets means all managed tools, never all tools on the machine.
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
MODULES_DIR="$REPO_ROOT/.modules"

if [[ ! -f "$MODULES_DIR/catalog.sh" || ! -f "$MODULES_DIR/state.sh" ]]; then
  source "$SCRIPT_DIR/common.sh"
  tool_shed_require_not_bootstrapped
  tool_shed_bootstrap_script "update.sh" "$@"
  exit $?
fi

source "$MODULES_DIR/catalog.sh"
source "$MODULES_DIR/state.sh"

list_mode=false
adopt_mode=false
list_args=()
for arg in "$@"; do
  case "$arg" in
    --list) list_mode=true ;;
    --adopt) adopt_mode=true ;;
    --allow-major|--include-services|--yes|--with-packages) list_args+=("$arg") ;;
    *) list_args+=("$arg") ;;
  esac
done
if [[ "$list_mode" == true ]]; then
  [[ "$adopt_mode" != true ]] || { echo "--list cannot be combined with --adopt." >&2; exit 2; }
  exec bash "$SCRIPT_DIR/list.sh" "${list_args[@]}"
fi

usage() {
  local bundle_pattern
  bundle_pattern="$(tool_shed_supported_bundles_pattern)"
  echo "Usage: bash .scripts/update.sh [BUNDLE_KEY|${bundle_pattern}|all|TOOL ...] [options]"
  echo "No targets: update all managed, installed tools. Missing tools are never installed."
  echo "  --dry-run, -n       Preview without downloads, metadata refreshes, or writes"
  echo "  --adopt             Record existing selected installations, without updating"
  echo "  --list              Show recorded tools and requested bundles"
  echo "  --allow-major       Allow package major-version changes"
  echo "  --include-services  Include database/service tools (requires --yes)"
  echo "  --yes               Confirm service-update restart and migration risks"
  echo "  --with-packages     Also update recorded Python/Go/Node developer profiles"
  echo "  --color MODE        Color output: auto|always|never"
  echo "  --progress MODE     Progress display: auto|on|off"
  echo "  --verbose, -v       Show command-level output"
}

export DRY_RUN=false UPDATE_ALLOW_MAJOR=false UPDATE_INCLUDE_SERVICES=false UPDATE_YES=false UPDATE_WITH_PACKAGES=false
adopt=false
verbose=false
color_mode="auto"
progress_mode="auto"
declare -a targets=()
args=("$@")
index=0
while (( index < ${#args[@]} )); do
  arg="${args[$index]}"
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --adopt) adopt=true ;;
    --list) ;;
    --allow-major) UPDATE_ALLOW_MAJOR=true ;;
    --include-services) UPDATE_INCLUDE_SERVICES=true ;;
    --yes) UPDATE_YES=true ;;
    --with-packages) UPDATE_WITH_PACKAGES=true ;;
    --verbose|-v) verbose=true ;;
    --color)
      index=$((index + 1))
      (( index < ${#args[@]} )) || { echo "Missing value for --color" >&2; usage >&2; exit 2; }
      color_mode="${args[$index]}"
      ;;
    --color=*) color_mode="${arg#--color=}" ;;
    --progress)
      index=$((index + 1))
      (( index < ${#args[@]} )) || { echo "Missing value for --progress" >&2; usage >&2; exit 2; }
      progress_mode="${args[$index]}"
      ;;
    --progress=*) progress_mode="${arg#--progress=}" ;;
    --help|-h) usage; exit 0 ;;
    -*) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
    *) targets+=("$arg") ;;
  esac
  index=$((index + 1))
done

case "$color_mode" in auto|always|never) ;; *) echo "Invalid --color mode: $color_mode" >&2; usage >&2; exit 2 ;; esac
case "$progress_mode" in auto|on|off) ;; *) echo "Invalid --progress mode: $progress_mode" >&2; usage >&2; exit 2 ;; esac

export TOOL_SHED_PROGRESS="$progress_mode"
tool_shed_set_verbose "$verbose"
tool_shed_set_color_mode "$color_mode"
tool_shed_color_init

prompt_adopt_unmanaged_tools() {
  local -a adopt_args=(--prompt)
  if [[ "$DRY_RUN" == true ]]; then adopt_args+=(--dry-run); fi
  bash "$SCRIPT_DIR/adopt.sh" "${adopt_args[@]}"
}

if [[ "$adopt" == true && ${#targets[@]} -eq 0 ]]; then
  echo "Adoption requires explicit tools or bundles, for example: --adopt cloud" >&2
  exit 2
fi

export PYTHON_PACKAGE_PROFILE="${PYTHON_PACKAGE_PROFILE:-full}" GO_PACKAGE_PROFILE="${GO_PACKAGE_PROFILE:-full}" NODE_PACKAGE_PROFILE="${NODE_PACKAGE_PROFILE:-full}"
declare -a selected=()
if (( ${#targets[@]} > 0 )); then
  while IFS= read -r tool; do
    [[ -n "$tool" ]] && selected+=("$tool")
  done < <(catalog_resolve_targets "${targets[@]}")
else
  while IFS= read -r tool; do selected+=("$tool"); done < <(tool_state_list)
fi

if (( ${#selected[@]} > 0 )); then
  for tool in "${selected[@]}"; do
    valid=false
    case "$tool" in identity|git-config|git-signing|ssh-key) valid=true ;; esac
    for known in "${UPDATEABLE_TOOLS[@]}"; do [[ "$tool" == "$known" ]] && valid=true; done
    [[ "$valid" == true ]] || { echo "Unsupported update target: $tool" >&2; exit 2; }
  done
fi

declare -a ordered=()
for known in "${UPDATEABLE_TOOLS[@]}" identity git-config git-signing ssh-key; do
  for tool in "${selected[@]}"; do [[ "$tool" == "$known" ]] && ordered+=("$tool"); done
done

if (( ${#ordered[@]} == 0 )); then
  if [[ "$adopt" != true ]] && prompt_adopt_unmanaged_tools; then exit 0; fi
  tool_shed_print_status info "No managed tools recorded. Use --adopt TOOL or --adopt BUNDLE for existing installations."
  exit 0
fi

successful=0
skipped=0
failures=0
export TOOL_SHED_UPDATE_REFRESHED=false
tool_shed_progress_init "update" "${#ordered[@]}"
for tool in "${ordered[@]}"; do
  tool_shed_progress_start_tool "$tool" 1
  tool_shed_print_status info "==> $tool"
  if [[ "$adopt" == true ]]; then
    case "$tool" in
      identity|git-config|git-signing|ssh-key)
        tool_shed_print_status warn "Not applicable: $tool"
        skipped=$((skipped + 1))
        tool_shed_progress_finish_tool
        continue
        ;;
    esac
    if tool_state_has "$tool"; then
      tool_shed_print_status warn "Already managed: $tool"
      skipped=$((skipped + 1))
    elif ! catalog_tool_present "$tool"; then
      tool_shed_print_status warn "Not installed: $tool"
      skipped=$((skipped + 1))
    elif [[ "$DRY_RUN" == true ]]; then
      tool_shed_print_status info "DRY RUN: would adopt $tool from $(catalog_tool_update_source "$tool")"
      successful=$((successful + 1))
    elif tool_state_record "$tool"; then
      tool_shed_print_status success "Adopted: $tool"
      successful=$((successful + 1))
    else
      tool_shed_print_status error "Adoption failed: $tool"
      failures=$((failures + 1))
    fi
    tool_shed_progress_finish_tool
    continue
  fi

  status=0
  tool_shed_run_with_output_mode env TOOL_SHED_UPDATE_INTERNAL=true TOOL_SHED_VERBOSE="${TOOL_SHED_VERBOSE:-0}" TOOL_SHED_PROGRESS="${TOOL_SHED_PROGRESS:-auto}" TOOL_SHED_COLOR="${TOOL_SHED_COLOR:-auto}" bash "$REPO_ROOT/$tool/update.sh" || status=$?
  case "$status" in
    0)
      successful=$((successful + 1))
      tool_shed_print_status success "Completed: $tool"
      ;;
    3)
      skipped=$((skipped + 1))
      tool_shed_print_status warn "Skipped: $tool"
      ;;
    *)
      tool_shed_print_status error "FAILED: $tool (exit $status)"
      failures=$((failures + 1))
      ;;
  esac
  tool_shed_progress_finish_tool
done

tool_shed_progress_finish

tool_shed_print_status info "Summary: $successful successful, $skipped skipped, $failures failed."
[[ "$failures" == 0 ]]

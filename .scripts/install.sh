#!/usr/bin/env bash

# ============================================================
# Root installer prompt (shell runtime)
# ============================================================
#
# Purpose:
#   Provide a simple interactive shell-runtime entrypoint that asks whether
#   to run bash helper installation and tool installation.
#
# Notes:
#   This script is intentionally shell-runtime only.
# ============================================================

set -euo pipefail

SCRIPT_PATH="${BASH_SOURCE:-$0}"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
source "$SCRIPT_DIR/common.sh"

REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [[ ! -f "$REPO_ROOT/.bash/install.sh" || ! -f "$REPO_ROOT/.modules/common.sh" ]]; then
  if [[ "${TOOL_SHED_BOOTSTRAPPED:-0}" == "1" ]]; then
    echo "Required installer files are missing from $REPO_ROOT and bootstrap already ran."
    exit 1
  fi

  tool_shed_bootstrap_script "install.sh" "$@"
  exit $?
fi

HAS_TTY=false
if [[ "${TOOL_SHED_FORCE_PROMPT:-0}" != "1" && -r /dev/tty && -w /dev/tty ]]; then
  HAS_TTY=true
fi

confirm() {
  local prompt="$1"
  local default="${2:-y}"
  local answer

  if [[ "${TOOL_SHED_NO_PROMPT:-0}" == "1" ]]; then
    [[ "$default" == "y" ]]
    return
  fi

  if [[ "$HAS_TTY" != true ]]; then
    if [[ "${TOOL_SHED_FORCE_PROMPT:-0}" == "1" ]]; then
      if [[ "$default" == "y" ]]; then
        read -r -p "$prompt [Y/n]: " answer
        answer="${answer:-Y}"
      else
        read -r -p "$prompt [y/N]: " answer
        answer="${answer:-N}"
      fi
      case "$answer" in
        y|Y|yes|YES) return 0 ;;
        *) return 1 ;;
      esac
    fi
    [[ "$default" == "y" ]]
    return
  fi

  if [[ "$default" == "y" ]]; then
    read -r -u 3 -p "$prompt [Y/n]: " answer
    answer="${answer:-Y}"
  else
    read -r -u 3 -p "$prompt [y/N]: " answer
    answer="${answer:-N}"
  fi

  case "$answer" in
    y|Y|yes|YES) return 0 ;;
    *) return 1 ;;
  esac
}

prompt_adopt_unmanaged_tools() {
  local -a adopt_args=(--prompt)
  if [[ "$DRY_RUN" == true ]]; then adopt_args+=(--dry-run); fi
  bash "$REPO_ROOT/.scripts/adopt.sh" "${adopt_args[@]}"
}

pick_tools_target() {
  local target="${1:-full}"
  local mode=""

  if [[ "${TOOL_SHED_NO_PROMPT:-0}" == "1" ]]; then
    printf '%s\n' "$target"
    return
  fi

  if [[ "$HAS_TTY" != true ]]; then
    printf '%s\n' "$target"
    return
  fi

  echo "Tools install mode:" > /dev/tty
  echo "  1) full (default)" > /dev/tty
  echo "  2) software-developer" > /dev/tty
  echo "  3) data-science" > /dev/tty
  echo "  4) cloud" > /dev/tty
  echo "  5) services" > /dev/tty
  echo "  6) ai" > /dev/tty
  echo "  7) Prompt by language" > /dev/tty
  read -r -u 3 -p "Mode [1]: " mode
  mode="${mode:-1}"

  case "$mode" in
    1) printf '%s\n' "full" ;;
    2) printf '%s\n' "software-developer" ;;
    3) printf '%s\n' "data-science" ;;
    4) printf '%s\n' "cloud" ;;
    5) printf '%s\n' "services" ;;
    6) printf '%s\n' "ai" ;;
    7) pick_language_targets ;;
    *) echo "Unknown mode: $mode. Falling back to full target." > /dev/tty; printf '%s\n' "full" ;;
  esac
}

pick_language_targets() {
  local py_profile="skip"
  local go_profile="skip"
  local node_profile="skip"
  local selected_any=false

  if confirm "Install Python language tools?" "y"; then
    py_profile="$(pick_package_set "Python")"
    selected_any=true
  fi

  if confirm "Install Go language tools?" "y"; then
    go_profile="$(pick_package_set "Go")"
    selected_any=true
  fi

  if confirm "Install Node language tools?" "y"; then
    node_profile="$(pick_package_set "Node")"
    selected_any=true
  fi

  if [[ "$selected_any" != true ]]; then
    echo "No language tools selected. Installing base non-language tool set." > /dev/tty
  fi

  local targets=(
    git
    curl
    wget
    unzip
    nvm
    kubectl
    helm
    docker
    dotnetcore
    vscode
  )

  case "$py_profile" in
    all) targets+=("python-full") ;;
    ai) targets+=("python-ai") ;;
  esac

  case "$go_profile" in
    all) targets+=("go-full") ;;
    ai) targets+=("go-ai") ;;
  esac

  case "$node_profile" in
    all|ai) targets+=("node-full") ;;
  esac

  printf '%s\n' "${targets[*]}"
}

pick_package_set() {
  local language="$1"
  local input

  read -r -u 3 -p "$language package set (all/ai) [all]: " input
  input="${input:-all}"

  if [[ "$input" == "all" || "$input" == "ai" ]]; then
    printf '%s\n' "$input"
    return
  fi

  echo "Unknown package set '$input' for $language. Using all." > /dev/tty
  printf '%s\n' "all"
}

if [[ "$HAS_TTY" == true ]]; then
  exec 3<>/dev/tty
fi

DRY_RUN=false
VERBOSE=false
COLOR_MODE="auto"
PROGRESS_MODE="auto"

parsed_args=()
argv=("$@")
index=0
while (( index < ${#argv[@]} )); do
  arg="${argv[$index]}"
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --verbose|-v) VERBOSE=true ;;
    --color)
      index=$((index + 1))
      (( index < ${#argv[@]} )) || { echo "Missing value for --color" >&2; exit 2; }
      COLOR_MODE="${argv[$index]}"
      ;;
    --color=*) COLOR_MODE="${arg#--color=}" ;;
    --progress)
      index=$((index + 1))
      (( index < ${#argv[@]} )) || { echo "Missing value for --progress" >&2; exit 2; }
      PROGRESS_MODE="${argv[$index]}"
      ;;
    --progress=*) PROGRESS_MODE="${arg#--progress=}" ;;
    --help|-h)
      echo "Usage: bash .scripts/install.sh [BUNDLE|TOOL ...] [options]"
      echo "  --dry-run, -n       Preview changes without installing"
      echo "  --verbose, -v       Stream command output from current operation"
      echo "  --color MODE        Color output: auto|always|never"
      echo "  --progress MODE     Progress display: auto|on|off"
      exit 0
      ;;
    *) parsed_args+=("$arg") ;;
  esac
  index=$((index + 1))
done

case "$COLOR_MODE" in auto|always|never) ;; *) echo "Invalid --color mode: $COLOR_MODE" >&2; exit 2 ;; esac
case "$PROGRESS_MODE" in auto|on|off) ;; *) echo "Invalid --progress mode: $PROGRESS_MODE" >&2; exit 2 ;; esac

if (( ${#parsed_args[@]} > 0 )); then
  tools_target="${parsed_args[*]}"
else
  tools_target="full"
fi

run_bash=false
run_tools=false

if confirm "Run bash helper install?" "y"; then
  run_bash=true
fi

if confirm "Run tools install?" "y"; then
  run_tools=true
  tools_target="$(pick_tools_target "$tools_target")"
fi

if [[ "$run_bash" == false && "$run_tools" == false ]]; then
  echo "Nothing selected. Exiting."
  exit 0
fi

if [[ "$run_bash" == true ]]; then
  bash "$REPO_ROOT/.bash/install.sh"
fi

if [[ "$run_tools" == true ]]; then
  read -r -a tool_args <<< "$tools_target"

  MODULES_DIR="$REPO_ROOT/.modules"
  source "$MODULES_DIR/common.sh"
  source "$MODULES_DIR/state.sh"

  export TOOL_SHED_PROGRESS="$PROGRESS_MODE"
  tool_shed_set_verbose "$VERBOSE"
  tool_shed_set_color_mode "$COLOR_MODE"
  tool_shed_color_init

  PYTHON_PACKAGE_PROFILE=full
  GO_PACKAGE_PROFILE=full
  NODE_PACKAGE_PROFILE=full
  for arg in "${tool_args[@]}"; do
    case "$arg" in
      python-ai|ai) PYTHON_PACKAGE_PROFILE=ai ;;
      python-core|python-dev) PYTHON_PACKAGE_PROFILE=core ;;
      python-full|python) PYTHON_PACKAGE_PROFILE=full ;;
      go-ai|ai) GO_PACKAGE_PROFILE=ai ;;
      go-core|go-dev) GO_PACKAGE_PROFILE=core ;;
      go-full|go) GO_PACKAGE_PROFILE=full ;;
      node-core|node-dev) NODE_PACKAGE_PROFILE=core ;;
      node-full|node) NODE_PACKAGE_PROFILE=full ;;
    esac
  done

  TARGET_LIST=()
  while IFS= read -r target; do
    [[ -n "$target" ]] && TARGET_LIST+=("$target")
  done < <(resolve_target_tools "${tool_args[@]}")

  failures=0
  skipped=0
  tool_shed_progress_init "install" "${#TARGET_LIST[@]}"
  for tool in "${TARGET_LIST[@]}"; do
    tool_shed_progress_start_tool "$tool" 1
    tool_shed_print_status info "==> $tool"
    module="$REPO_ROOT/$tool/install.sh"
    if [[ ! -f "$module" ]]; then
      tool_shed_print_status error "Missing module installer: $module"
      failures=$((failures + 1))
      tool_shed_progress_finish_tool
      continue
    fi
    status=0
    tool_shed_run_with_output_mode env DRY_RUN="$DRY_RUN" TOOL_SHED_VERBOSE="${TOOL_SHED_VERBOSE:-0}" TOOL_SHED_PROGRESS="${TOOL_SHED_PROGRESS:-auto}" TOOL_SHED_COLOR="${TOOL_SHED_COLOR:-auto}" PYTHON_PACKAGE_PROFILE="$PYTHON_PACKAGE_PROFILE" GO_PACKAGE_PROFILE="$GO_PACKAGE_PROFILE" NODE_PACKAGE_PROFILE="$NODE_PACKAGE_PROFILE" bash "$module" || status=$?
    case "$status" in
      0)
        tool_shed_print_status success "Completed: $tool"
        ;;
      3)
        tool_shed_print_status warn "Module install skipped: $tool"
        skipped=$((skipped + 1))
        ;;
      *)
        tool_shed_print_status error "Module install failed: $tool"
        failures=$((failures + 1))
        ;;
    esac
    tool_shed_progress_finish_tool
  done

  tool_shed_progress_finish

  tool_shed_print_status info "Summary: $(( ${#TARGET_LIST[@]} - failures - skipped )) successful, $skipped skipped, $failures failed."
  [[ $failures -eq 0 ]] || { tool_shed_print_status error "Install finished with $failures failure(s)."; exit 1; }
fi

prompt_adopt_unmanaged_tools

echo "Root install flow complete."

if [[ "$HAS_TTY" == true ]]; then
  exec 3>&-
fi

#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Shared platform primitives
# ============================================================
#
# Purpose:
#   Provide only OS detection and package-manager primitives.
#
# Notes:
#   Tool-specific behavior remains in each tool directory.
# ============================================================

MODULES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"
source "$MODULES_DIR/common.sh"
source "$MODULES_DIR/state.sh"
source "$MODULES_DIR/tool-catalog.sh"

module_platform_name() {
  case "${TOOL_SHED_OS_OVERRIDE:-$(uname -s)}" in
    Darwin) printf '%s\n' mac ;;
    Linux) printf '%s\n' linux ;;
    MINGW*|MSYS*|CYGWIN*|Windows_NT) printf '%s\n' windows ;;
    *)
      if [[ -n "${WSL_DISTRO_NAME:-}" || "$(uname -r 2>/dev/null || true)" == *Microsoft* ]]; then
        printf '%s\n' linux
      else
        echo "Unsupported OS: ${TOOL_SHED_OS_OVERRIDE:-$(uname -s)}" >&2
        return 1
      fi
      ;;
  esac
}
MODULE_PLATFORM="$(module_platform_name)"

module_run() {
  if [[ "${DRY_RUN:-false}" == true ]]; then
    printf 'DRY RUN:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

module_require_command() {
  command -v "$1" >/dev/null 2>&1 || { echo "Required command not found: $1" >&2; return 1; }
}

#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Shared platform operations
# ============================================================
#
# Purpose:
#   Provide platform primitives for standalone tool module scripts.
#
# Notes:
#   Tool modules own their identity and CLI. This file provides only
#   OS detection and platform-specific install/update/remove primitives.
# ============================================================

MODULES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"
source "$MODULES_DIR/common.sh"
source "$MODULES_DIR/state.sh"
source "$MODULES_DIR/tool-catalog.sh"

MODULE_PLATFORM="${TOOL_SHED_OS_OVERRIDE:-$(uname -s)}"
case "$MODULE_PLATFORM" in
  Darwin)
    MODULE_PLATFORM=mac
    source "$MODULES_DIR/macos.sh"
    ;;
  Linux)
    MODULE_PLATFORM=linux
    source "$MODULES_DIR/linux.sh"
    ;;
  MINGW*|MSYS*|CYGWIN*|Windows_NT)
    MODULE_PLATFORM=windows
    source "$MODULES_DIR/windows.sh"
    ;;
  *)
    if [[ -n "${WSL_DISTRO_NAME:-}" || "$(uname -r 2>/dev/null || true)" == *Microsoft* ]]; then
      MODULE_PLATFORM=linux
      source "$MODULES_DIR/linux.sh"
    else
      echo "Unsupported OS: $MODULE_PLATFORM" >&2
      return 1 2>/dev/null || exit 1
    fi
    ;;
esac

module_run() {
  if [[ "${DRY_RUN:-false}" == true ]]; then
    printf 'DRY RUN:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

#!/usr/bin/env bash

# ============================================================
# elasticsearch installer
# ============================================================
#
# Purpose:
#   Install elasticsearch independently of bundle and central controller scripts.
#
# Notes:
#   Uses repository-local state and platform primitives. Dry-run mode
#   performs no package installation or state changes.
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"

# Bootstrap this module when it is downloaded without its checkout files.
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

DRY_RUN=false
VERBOSE=false
for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --verbose|-v) VERBOSE=true ;;
    --help|-h)
      echo "Usage: bash elasticsearch/install.sh [--dry-run] [--verbose]"
      exit 0
      ;;
  esac
done

if [[ "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would install elasticsearch"
else
  if [[ "$MODULE_PLATFORM" == mac ]]; then
    install_mac elasticsearch
  elif [[ "$MODULE_PLATFORM" == linux ]]; then
    install_linux elasticsearch
  else
    install_windows elasticsearch
  fi
fi

if [[ "$DRY_RUN" != true ]] && catalog_tool_present elasticsearch; then
  tool_state_record elasticsearch || true
fi

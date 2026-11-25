#!/usr/bin/env bash

# ============================================================
# git-config uninstaller
# ============================================================
#
# Purpose:
#   Uninstall git-config independently of bundle and central controller scripts.
#
# Notes:
#   Dry-run mode performs no removal. The state record is removed only
#   when the tool is no longer present.
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"

# Bootstrap this module when it is downloaded without its checkout files.
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap git-config/uninstall.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/git-config/uninstall.sh" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: git-config/uninstall.sh was not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/git-config/uninstall.sh" "$@"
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
      echo "Usage: bash git-config/uninstall.sh [--dry-run] [--verbose]"
      exit 0
      ;;
  esac
done

if [[ "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would uninstall git-config"
else
  if [[ "$MODULE_PLATFORM" == mac ]]; then
    while IFS=$'\t' read -r manager package source; do
      [[ "$manager" == brew-formula ]] && brew uninstall --force "$package" 2>/dev/null || true
      [[ "$manager" == brew-cask ]] && brew uninstall --cask --force "$package" 2>/dev/null || true
    done < <(tool_package_specs git-config)
  elif [[ "$MODULE_PLATFORM" == linux ]]; then
    while IFS=$'\t' read -r manager package source; do
      [[ "$manager" == apt ]] && remove_linux_package="$package" || true
    done < <(tool_package_specs git-config)
    for package in "${remove_linux_package:-}"; do
      dpkg -s "$package" >/dev/null 2>&1 && {
        if [[ "$(id -u)" == 0 ]]; then apt-get purge -y "$package"; else sudo apt-get purge -y "$package"; fi
      } || true
    done
  else
    while IFS=$'\t' read -r manager package source; do
      [[ "$manager" == winget || "$manager" == winget-store ]] && winget uninstall --exact --id "$package" --silent --disable-interactivity 2>/dev/null || true
    done < <(tool_package_specs git-config)
  fi
fi

if [[ "$DRY_RUN" != true ]] && ! catalog_tool_present git-config; then
  tool_state_remove git-config || true
fi

#!/usr/bin/env bash

# ============================================================
# dotnetcore updater
# ============================================================
#
# Purpose:
#   Update dotnetcore independently of bundle and central controller scripts.
#
# Notes:
#   A dry run never refreshes metadata or changes state. Managed tools
#   keep the existing package/source and major-version safety behavior.
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"

# Bootstrap this module when it is downloaded without its checkout files.
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap dotnetcore/update.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/dotnetcore/update.sh" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: dotnetcore/update.sh was not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/dotnetcore/update.sh" "$@"
  rc=$?
  rm -rf "$tmpdir"
  exit "$rc"
fi
source "$SCRIPT_DIR/../.modules/platform.sh"

DRY_RUN=false
ALLOW_MAJOR=false
VERBOSE=false
for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --allow-major) ALLOW_MAJOR=true ;;
    --verbose|-v) VERBOSE=true ;;
    --help|-h)
      echo "Usage: bash dotnetcore/update.sh [--dry-run] [--allow-major] [--verbose]"
      exit 0
      ;;
  esac
done

if [[ "$DRY_RUN" != true ]] && ! tool_state_read dotnetcore; then
  echo "SKIPPED: dotnetcore is not managed. Use bash update.sh --adopt dotnetcore first." >&2
  exit 3
fi

if [[ -f "$(tool_state_dir)/pins/dotnetcore" ]]; then
  echo "SKIPPED: dotnetcore is pinned in the tool-shed state directory."
  exit 3
fi

if [[ "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would check and update dotnetcore"
  exit 0
fi

if [[ "$MODULE_PLATFORM" == mac ]]; then
  if [[ "${STATE_MANAGER:-direct}" == brew-formula ]]; then
    HOMEBREW_NO_AUTO_UPDATE=1 brew upgrade --formula "$STATE_PACKAGE" 2>/dev/null || true
  elif [[ "${STATE_MANAGER:-direct}" == brew-cask ]]; then
    HOMEBREW_NO_AUTO_UPDATE=1 brew upgrade --cask "$STATE_PACKAGE" 2>/dev/null || true
  else
    echo "SKIPPED: unsupported update source for dotnetcore." >&2
    exit 3
  fi
elif [[ "$MODULE_PLATFORM" == windows ]]; then
  if [[ "${STATE_MANAGER:-direct}" == winget || "${STATE_MANAGER:-direct}" == winget-store ]]; then
    winget upgrade --exact --id "$STATE_PACKAGE" --disable-interactivity --accept-source-agreements --accept-package-agreements || true
  else
    echo "SKIPPED: unsupported update source for dotnetcore." >&2
    exit 3
  fi
else
  if [[ "${STATE_MANAGER:-direct}" == apt ]]; then
    if [[ "$(id -u)" == 0 ]]; then apt-get install --only-upgrade -y "$STATE_PACKAGE"; else sudo apt-get install --only-upgrade -y "$STATE_PACKAGE"; fi
  else
    echo "SKIPPED: dotnetcore has no supported package-manager update on this platform." >&2
    exit 3
  fi
fi

tool_state_record dotnetcore || exit 1

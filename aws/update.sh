#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"
# Stand-alone bootstrap
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap aws/update.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/aws/update.sh" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: aws/update.sh was not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/aws/update.sh" "$@"
  rc=$?
  rm -rf "$tmpdir"
  exit "$rc"
fi
source "$SCRIPT_DIR/../.modules/platform.sh"
DRY_RUN="${DRY_RUN:-false}"
for arg in "$@"; do case "$arg" in --dry-run|-n) DRY_RUN=true ;; --allow-major) ;; --help|-h) echo "Usage: bash aws/update.sh [--dry-run] [--allow-major]"; exit 0 ;; esac; done

if [[ "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would check and update AWS CLI"
elif [[ "$MODULE_PLATFORM" == mac ]]; then
  HOMEBREW_NO_AUTO_UPDATE=1 brew upgrade awscli
elif [[ "$MODULE_PLATFORM" == windows ]]; then
  winget upgrade --exact --id Amazon.AWSCLI --disable-interactivity --accept-source-agreements --accept-package-agreements
else
  echo "AWS CLI v2 on Linux is not package-manager managed here; use the official installer." >&2
  exit 3
fi

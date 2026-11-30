#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"
# Stand-alone bootstrap
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap aws/uninstall.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/aws/uninstall.sh" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: aws/uninstall.sh was not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/aws/uninstall.sh" "$@"
  rc=$?
  rm -rf "$tmpdir"
  exit "$rc"
fi
source "$SCRIPT_DIR/../.modules/platform.sh"
DRY_RUN="${DRY_RUN:-false}"
for arg in "$@"; do case "$arg" in --dry-run|-n) DRY_RUN=true ;; --help|-h) echo "Usage: bash aws/uninstall.sh [--dry-run]"; exit 0 ;; esac; done

if [[ "$MODULE_PLATFORM" == mac ]]; then
  if brew list --versions awscli >/dev/null 2>&1; then
    if [[ "$DRY_RUN" == true ]]; then echo "DRY RUN: would run brew uninstall awscli"; else brew uninstall awscli; fi
  else echo "AWS CLI is not installed by Homebrew."; fi
elif [[ "$MODULE_PLATFORM" == linux ]]; then
  if [[ "$DRY_RUN" == true ]]; then
    command -v aws >/dev/null 2>&1 && echo "DRY RUN: would uninstall AWS CLI v2" || echo "AWS CLI is not installed."
  elif [[ -x /usr/local/aws-cli/v2/current/uninstall ]]; then
    if [[ "$(id -u)" == 0 ]]; then /usr/local/aws-cli/v2/current/uninstall; else sudo /usr/local/aws-cli/v2/current/uninstall; fi
  else echo "AWS CLI is not installed."
  fi
else
  if [[ "$DRY_RUN" == true ]]; then echo "DRY RUN: would run winget uninstall --exact --id Amazon.AWSCLI"; else winget uninstall --exact --id Amazon.AWSCLI --silent --disable-interactivity; fi
fi

#!/usr/bin/env bash

# ============================================================
# Helm updateer
# ============================================================
#
# Purpose:
#   Update Helm independently of bundle and central controller scripts.
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"

# Bootstrap this module when downloaded outside a tool-shed checkout.
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap helm/update.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/helm/update.sh" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: helm/update.sh was not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/helm/update.sh" "$@"
  rc=$?
  rm -rf "$tmpdir"
  exit $rc
fi
# Stand-alone bootstrap
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap helm/update.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/helm/update.sh" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: helm/update.sh was not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/helm/update.sh" "$@"
  rc=$?
  rm -rf "$tmpdir"
  exit "$rc"
fi
source "$SCRIPT_DIR/../.modules/platform.sh"

DRY_RUN="${DRY_RUN:-false}"
VERBOSE="${TOOL_SHED_VERBOSE:-false}"
ALLOW_MAJOR="${UPDATE_ALLOW_MAJOR:-${ALLOW_MAJOR:-false}}"
for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
  --allow-major) ALLOW_MAJOR=true ;;
    --verbose|-v) VERBOSE=true ;;
    --help|-h)
      echo "Usage: bash helm/update.sh [--dry-run] [--verbose]"
      exit 0
      ;;
  esac
done

if [[ "$DRY_RUN" != true ]] && ! tool_state_read helm; then
  echo "SKIPPED: helm is not managed. Use bash update.sh --adopt helm first." >&2
  exit 3
fi
if [[ -f "$(tool_state_dir)/pins/helm" ]]; then
  echo "SKIPPED: helm is pinned in the tool-shed state directory."
  exit 3
fi
if [[ "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would check and update helm"
  exit 0
fi
if [[ "$MODULE_PLATFORM" == mac && "${STATE_MANAGER:-direct}" == brew-formula ]]; then
  HOMEBREW_NO_AUTO_UPDATE=1 brew upgrade --formula helm
elif [[ "$MODULE_PLATFORM" == windows && "${STATE_MANAGER:-direct}" == winget ]]; then
  winget upgrade --exact --id "$STATE_PACKAGE" --disable-interactivity --accept-source-agreements --accept-package-agreements
elif [[ "$MODULE_PLATFORM" == linux && "${STATE_MANAGER:-direct}" == apt ]]; then
  if [[ "$(id -u)" == 0 ]]; then apt-get install --only-upgrade -y helm; else sudo apt-get install --only-upgrade -y helm; fi
elif [[ "$MODULE_PLATFORM" == linux && "${STATE_MANAGER:-direct}" == direct ]]; then
  architecture=amd64
  [[ "$(uname -m)" != aarch64 && "$(uname -m)" != arm64 ]] || architecture=arm64
  if [[ "$DRY_RUN" == true ]]; then
    echo "DRY RUN: would resolve and verify the latest Helm Linux release."
  else
    command -v curl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1 || { echo "curl and jq are required for Helm updates." >&2; exit 1; }
    metadata="$(curl -fsSL https://api.github.com/repos/helm/helm/releases/latest)"
    version="$(jq -er .tag_name <<< "$metadata")"
    module_direct_major_allowed "$STATE_VERSION" "$version" || exit $?
    archive="helm-$version-linux-$architecture.tar.gz"
    url="https://get.helm.sh/$archive"
    checksum="$(curl -fsSL "$url.sha256sum" | awk '{print $1}')"
    temporary="$(mktemp -d)"; trap 'rm -rf "$temporary"' EXIT
    curl -fsSL "$url" -o "$temporary/$archive"
    module_direct_checksum "$temporary/$archive" "$checksum" || exit $?
    tar -xzf "$temporary/$archive" -C "$temporary"
    STATE_PATH="$STATE_PATH" module_direct_replace "$temporary/$archive" helm "$temporary/linux-$architecture"
  fi
else
  echo "SKIPPED: unsupported update source for helm." >&2
  exit 3
fi
tool_state_record helm || exit 1

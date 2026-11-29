#!/usr/bin/env bash

# ============================================================
# Helm installer
# ============================================================
#
# Purpose:
#   Install Helm independently of bundle and central controller scripts.
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"

# Bootstrap this module when downloaded outside a tool-shed checkout.
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap helm/install.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/helm/install.sh" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: helm/install.sh was not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/helm/install.sh" "$@"
  rc=$?
  rm -rf "$tmpdir"
  exit $rc
fi
source "$SCRIPT_DIR/../.modules/platform.sh"

DRY_RUN="${DRY_RUN:-false}"
VERBOSE="${TOOL_SHED_VERBOSE:-false}"
for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --verbose|-v) VERBOSE=true ;;
    --help|-h)
      echo "Usage: bash helm/install.sh [--dry-run] [--verbose]"
      exit 0
      ;;
  esac
done

if [[ "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would install helm"
else
  if [[ "$MODULE_PLATFORM" == mac ]]; then
    brew install helm
  elif [[ "$MODULE_PLATFORM" == linux ]]; then
    if command -v helm >/dev/null 2>&1; then
      echo "helm is already installed."
    elif command -v brew >/dev/null 2>&1; then
      brew install helm
    else
      command -v curl >/dev/null 2>&1 && command -v tar >/dev/null 2>&1 && command -v jq >/dev/null 2>&1 || { echo "curl, tar, and jq are required for Helm on Linux." >&2; exit 1; }
      architecture=amd64
      [[ "$(uname -m)" != aarch64 && "$(uname -m)" != arm64 ]] || architecture=arm64
      metadata="$(curl -fsSL https://api.github.com/repos/helm/helm/releases/latest)"
      version="$(jq -er .tag_name <<< "$metadata")"
      archive="helm-$version-linux-$architecture.tar.gz"
      url="https://get.helm.sh/$archive"
      checksum="$(curl -fsSL "$url.sha256sum" | awk '{print $1}')"
      temporary="$(mktemp -d)"
      trap 'rm -rf "$temporary"' EXIT
      curl -fsSL "$url" -o "$temporary/$archive"
      actual="$(shasum -a 256 "$temporary/$archive" 2>/dev/null | awk '{print $1}')"
      [[ -z "$checksum" || "$actual" == "$checksum" ]] || { echo "Checksum mismatch: $archive" >&2; exit 1; }
      tar -xzf "$temporary/$archive" -C "$temporary"
      if [[ "$(id -u)" == 0 ]]; then install -m 0755 "$temporary/linux-$architecture/helm" /usr/local/bin/helm
      else sudo -n install -m 0755 "$temporary/linux-$architecture/helm" /usr/local/bin/helm; fi
    fi
  else
    if ! command -v winget >/dev/null 2>&1; then
      echo "winget is required for Helm on Windows but was not found in PATH." >&2
      exit 1
    fi
    if winget list --exact --id Helm.Helm >/dev/null 2>&1 || command -v helm >/dev/null 2>&1; then
      echo "helm is already installed."
    else
      winget install --exact --id Helm.Helm --silent --disable-interactivity --accept-source-agreements --accept-package-agreements
    fi
  fi
fi

if [[ "$DRY_RUN" != true ]] && catalog_tool_present helm; then
  tool_state_record helm || true
fi

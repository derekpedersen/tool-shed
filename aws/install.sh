#!/usr/bin/env bash

# ============================================================
# AWS CLI installer
# ============================================================
#
# Purpose:
#   Install AWS CLI directly on the detected platform.
# ============================================================

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"

# Stand-alone bootstrap
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap aws/install.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/aws/install.sh" || ! -d "$extracted/.modules" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: aws/install.sh or shared modules were not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/aws/install.sh" "$@"
  rc=$?
  rm -rf "$tmpdir"
  exit "$rc"
fi
DRY_RUN="${DRY_RUN:-false}"
VERBOSE="${TOOL_SHED_VERBOSE:-false}"

for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --verbose|-v) VERBOSE=true ;;
    --help|-h) echo "Usage: bash aws/install.sh [--dry-run] [--verbose]"; exit 0 ;;
  esac
done

OS="${TOOL_SHED_OS_OVERRIDE:-$(uname -s)}"
case "$OS" in
  Darwin)
    if ! command -v brew >/dev/null 2>&1; then
      [[ "$DRY_RUN" == true ]] && echo "DRY RUN: would install Homebrew, then awscli" || { echo "Homebrew is required for AWS CLI on macOS." >&2; exit 1; }
    elif brew list --versions awscli >/dev/null 2>&1 || command -v aws >/dev/null 2>&1; then
      echo "AWS CLI is already installed."
    elif [[ "$DRY_RUN" == true ]]; then
      echo "DRY RUN: would run brew install awscli"
    else
      HOMEBREW_NO_AUTO_UPDATE=1 brew install awscli
    fi
    ;;
  Linux)
    if command -v aws >/dev/null 2>&1; then
      echo "AWS CLI is already installed."
    elif [[ "$DRY_RUN" == true ]]; then
      echo "DRY RUN: would install AWS CLI v2 using the official Linux installer"
    else
      command -v curl unzip >/dev/null 2>&1 || { echo "curl and unzip are required." >&2; exit 1; }
      . /etc/os-release
      case "${ID:-}:${ID_LIKE:-}" in *debian*|*ubuntu*|linuxmint:*|*:debian*|*:ubuntu*) ;; *) echo "AWS CLI Linux installer requires Debian-based Linux." >&2; exit 1 ;; esac
      case "$(dpkg --print-architecture)" in amd64) arch=x86_64 ;; arm64) arch=aarch64 ;; *) echo "Unsupported AWS architecture." >&2; exit 1 ;; esac
      tmpdir="$(mktemp -d)"
      curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-$arch.zip" -o "$tmpdir/aws.zip"
      unzip -q "$tmpdir/aws.zip" -d "$tmpdir"
      if [[ "$(id -u)" == 0 ]]; then "$tmpdir/aws/install" --update; else sudo "$tmpdir/aws/install" --update; fi
      rm -rf "$tmpdir"
    fi
    ;;
  MINGW*|MSYS*|CYGWIN*|Windows_NT)
    if command -v aws >/dev/null 2>&1; then
      echo "AWS CLI is already installed."
    elif [[ "$DRY_RUN" == true ]]; then
      echo "DRY RUN: would run winget install --exact --id Amazon.AWSCLI"
    else
      winget install --exact --id Amazon.AWSCLI --silent --disable-interactivity --accept-source-agreements --accept-package-agreements
    fi
    ;;
  *) echo "Unsupported OS: $OS" >&2; exit 1 ;;
esac

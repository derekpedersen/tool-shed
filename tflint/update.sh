#!/usr/bin/env bash

# ============================================================
# tflint update
# ============================================================
#
# Purpose:
#   Update tflint independently without central module controllers.
# ============================================================

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"

# Stand-alone bootstrap
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap tflint/update.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/tflint/update.sh" || ! -d "$extracted/.modules" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: tflint/update.sh or shared modules were not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/tflint/update.sh" "$@"
  rc=$?
  rm -rf "$tmpdir"
  exit "$rc"
fi
source "$SCRIPT_DIR/../.modules/platform.sh"

DRY_RUN="${DRY_RUN:-false}"
ALLOW_MAJOR="${UPDATE_ALLOW_MAJOR:-${ALLOW_MAJOR:-false}}"
UPDATE_INCLUDE_SERVICES="${UPDATE_INCLUDE_SERVICES:-false}"
UPDATE_YES="${UPDATE_YES:-false}"
for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --allow-major) ALLOW_MAJOR=true ;;
    --include-services) UPDATE_INCLUDE_SERVICES=true ;;
    --yes) UPDATE_YES=true ;;
    --verbose|-v) VERBOSE=true ;;
    --help|-h) echo "Usage: bash tflint/update.sh [--dry-run] [--allow-major] [--verbose]"; exit 0 ;;
  esac
done

successful=0
skipped=0
failures=0

if [[ "$DRY_RUN" != true ]]; then
  if ! tool_state_read tflint; then
    echo "SKIPPED: tflint is not managed. Use bash update.sh --adopt tflint first."
    skipped=1
  fi
fi
if [[ "$skipped" == 0 && -f "$(tool_state_dir)/pins/tflint" ]]; then
  echo "SKIPPED: tflint is pinned."
  skipped=1
fi

for service in postgres redis mysql clickhouse mongodb rabbitmq elasticsearch kafka; do
  if [[ "tflint" == "$service" && "$skipped" == 0 ]]; then
    if [[ "$UPDATE_INCLUDE_SERVICES" != true || "$UPDATE_YES" != true ]]; then
      echo "SKIPPED: tflint requires --include-services --yes after taking a backup."
      skipped=1
    fi
  fi
done

if [[ "${STATE_MANAGER:-direct}" == rustup && "tflint" == rust ]] && [[ "$ALLOW_MAJOR" != true ]]; then
  echo "SKIPPED: Rust updates require explicit major-version policy review."
  skipped=1
elif [[ "${STATE_MANAGER:-direct}" == juliaup && "tflint" == julia ]] && [[ "$ALLOW_MAJOR" != true ]]; then
  echo "SKIPPED: Juliaup updates require --allow-major."
  skipped=1
fi

if [[ "$skipped" == 0 && "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would check and update tflint"
  successful=1
elif [[ "$skipped" == 0 ]]; then
  case "${STATE_MANAGER:-direct}" in
    brew-formula)
      HOMEBREW_NO_AUTO_UPDATE=1 brew upgrade --formula "${STATE_PACKAGE:-tflint}" || failures=1
      ;;
    brew-cask)
      HOMEBREW_NO_AUTO_UPDATE=1 brew upgrade --cask "${STATE_PACKAGE:-tflint}" || failures=1
      ;;
    apt)
      if [[ "$(id -u)" == 0 ]]; then apt-get install --only-upgrade --no-remove -y "${STATE_PACKAGE:-tflint}" || failures=1; else sudo apt-get install --only-upgrade --no-remove -y "${STATE_PACKAGE:-tflint}" || failures=1; fi
      ;;
    winget|winget-store)
      winget upgrade --exact --id "${STATE_PACKAGE:-tflint}" --disable-interactivity --accept-source-agreements --accept-package-agreements || failures=1
      ;;
    rustup)
      rustup update --no-self-update || failures=1
      ;;
    juliaup)
      juliaup update || failures=1
      ;;
    nvm)
      echo "SKIPPED: Node/NVM updates require NVM shell initialization."
      skipped=1
      ;;
    direct)
      if [[ "$MODULE_PLATFORM" == linux && "$DRY_RUN" == true ]]; then
        echo "DRY RUN: would verify the latest tflint Linux release."; successful=1
      elif [[ "$MODULE_PLATFORM" == linux ]]; then
        arch="$(module_linux_arch)" || failures=1
        [[ "$failures" == 0 ]] && module_github_direct_update terraform-linters/tflint "tflint_linux_$arch.zip" tflint "$STATE_PATH" "$STATE_VERSION" || failures=1
      else echo "SKIPPED: tflint direct updates are supported only on Linux."; skipped=1; fi
      ;;
    *)
      echo "SKIPPED: unknown update source for tflint."
      skipped=1
      ;;
  esac
  if [[ "$failures" == 0 && "$skipped" == 0 ]]; then
    PYTHON_PACKAGE_PROFILE="${STATE_PROFILE:-full}" GO_PACKAGE_PROFILE="${STATE_PROFILE:-full}" NODE_PACKAGE_PROFILE="${STATE_PROFILE:-full}" tool_state_record tflint || failures=1
    [[ "$failures" == 0 ]] && successful=1
  fi
fi

printf 'Summary: %d successful, %d skipped, %d failed.
' "$successful" "$skipped" "$failures"
[[ "$failures" == 0 ]]

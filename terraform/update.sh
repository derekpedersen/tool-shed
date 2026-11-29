#!/usr/bin/env bash

# ============================================================
# terraform update
# ============================================================
#
# Purpose:
#   Update terraform independently without central module controllers.
# ============================================================

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"

# Stand-alone bootstrap
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap terraform/update.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/terraform/update.sh" || ! -d "$extracted/.modules" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: terraform/update.sh or shared modules were not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/terraform/update.sh" "$@"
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
    --help|-h) echo "Usage: bash terraform/update.sh [--dry-run] [--allow-major] [--verbose]"; exit 0 ;;
  esac
done

successful=0
skipped=0
failures=0

if [[ "$DRY_RUN" != true ]]; then
  if ! tool_state_read terraform; then
    echo "SKIPPED: terraform is not managed. Use bash update.sh --adopt terraform first."
    skipped=1
  fi
fi
if [[ "$skipped" == 0 && -f "$(tool_state_dir)/pins/terraform" ]]; then
  echo "SKIPPED: terraform is pinned."
  skipped=1
fi

for service in postgres redis mysql clickhouse mongodb rabbitmq elasticsearch kafka; do
  if [[ "terraform" == "$service" && "$skipped" == 0 ]]; then
    if [[ "$UPDATE_INCLUDE_SERVICES" != true || "$UPDATE_YES" != true ]]; then
      echo "SKIPPED: terraform requires --include-services --yes after taking a backup."
      skipped=1
    fi
  fi
done

if [[ "${STATE_MANAGER:-direct}" == rustup && "terraform" == rust ]] && [[ "$ALLOW_MAJOR" != true ]]; then
  echo "SKIPPED: Rust updates require explicit major-version policy review."
  skipped=1
elif [[ "${STATE_MANAGER:-direct}" == juliaup && "terraform" == julia ]] && [[ "$ALLOW_MAJOR" != true ]]; then
  echo "SKIPPED: Juliaup updates require --allow-major."
  skipped=1
fi

if [[ "$skipped" == 0 && "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would check and update terraform"
  successful=1
elif [[ "$skipped" == 0 ]]; then
  case "${STATE_MANAGER:-direct}" in
    brew-formula)
      HOMEBREW_NO_AUTO_UPDATE=1 brew upgrade --formula "${STATE_PACKAGE:-terraform}" || failures=1
      ;;
    brew-cask)
      HOMEBREW_NO_AUTO_UPDATE=1 brew upgrade --cask "${STATE_PACKAGE:-terraform}" || failures=1
      ;;
    apt)
      if [[ "$(id -u)" == 0 ]]; then apt-get install --only-upgrade --no-remove -y "${STATE_PACKAGE:-terraform}" || failures=1; else sudo apt-get install --only-upgrade --no-remove -y "${STATE_PACKAGE:-terraform}" || failures=1; fi
      ;;
    winget|winget-store)
      winget upgrade --exact --id "${STATE_PACKAGE:-terraform}" --disable-interactivity --accept-source-agreements --accept-package-agreements || failures=1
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
      if [[ "$MODULE_PLATFORM" != linux ]]; then
        echo "SKIPPED: terraform direct updates are supported only on Linux."; skipped=1
      elif [[ "$DRY_RUN" == true ]]; then
        echo "DRY RUN: would verify the latest Terraform Linux release."; successful=1
      else
        arch="$(module_linux_arch)" || failures=1
        command -v curl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1 && command -v unzip >/dev/null 2>&1 || failures=1
        if [[ "$failures" == 0 ]]; then
          metadata="$(curl -fsSL https://api.github.com/repos/hashicorp/terraform/releases/latest)" || failures=1
          version="$(jq -er .tag_name <<< "$metadata")"; version="${version#v}"
          module_direct_major_allowed "$STATE_VERSION" "$version" || failures=1
          archive="terraform_${version}_linux_${arch}.zip"
          temporary="$(mktemp -d)"; trap 'rm -rf "$temporary"' EXIT
          curl -fsSL "https://releases.hashicorp.com/terraform/$version/$archive" -o "$temporary/$archive" || failures=1
          checksum="$(curl -fsSL "https://releases.hashicorp.com/terraform/$version/terraform_${version}_SHA256SUMS" | awk -v file="$archive" '$2 == file {print $1; exit}')"
          module_direct_checksum "$temporary/$archive" "$checksum" || failures=1
          unzip -q "$temporary/$archive" -d "$temporary" || failures=1
          [[ "$failures" == 0 ]] && STATE_PATH="$STATE_PATH" module_direct_replace terraform terraform "$temporary" || failures=1
        fi
      fi
      ;;
    *)
      echo "SKIPPED: unknown update source for terraform."
      skipped=1
      ;;
  esac
  if [[ "$failures" == 0 && "$skipped" == 0 ]]; then
    PYTHON_PACKAGE_PROFILE="${STATE_PROFILE:-full}" GO_PACKAGE_PROFILE="${STATE_PROFILE:-full}" NODE_PACKAGE_PROFILE="${STATE_PROFILE:-full}" tool_state_record terraform || failures=1
    [[ "$failures" == 0 ]] && successful=1
  fi
fi

printf 'Summary: %d successful, %d skipped, %d failed.
' "$successful" "$skipped" "$failures"
[[ "$failures" == 0 ]]

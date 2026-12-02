#!/usr/bin/env bash

# ============================================================
# terraform install
# ============================================================
#
# Purpose:
#   Install terraform independently without central module controllers.
# ============================================================

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"
# Stand-alone bootstrap
if [[ ! -f "$SCRIPT_DIR/../.modules/platform.sh" && "${TOOL_SHED_BOOTSTRAPPED:-0}" != "1" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "curl is required to bootstrap terraform/install.sh" >&2; exit 1; }
  repo="${TOOL_SHED_REPO:-derekpedersen/tool-shed}"
  ref="${TOOL_SHED_REF:-main}"
  tmpdir="$(mktemp -d)"
  archive="$tmpdir/tool-shed.tar.gz"
  curl -fsSL "https://codeload.github.com/$repo/tar.gz/refs/heads/$ref" -o "$archive" || { rm -rf "$tmpdir"; exit 1; }
  tar -xzf "$archive" -C "$tmpdir" || { rm -rf "$tmpdir"; exit 1; }
  extracted="$(find "$tmpdir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  if [[ -z "$extracted" || ! -f "$extracted/terraform/install.sh" ]]; then
    rm -rf "$tmpdir"
    echo "Standalone bootstrap failed: terraform/install.sh was not found." >&2
    exit 1
  fi
  TOOL_SHED_BOOTSTRAPPED=1 TOOL_SHED_REF="$ref" TOOL_SHED_REPO="$repo" bash "$extracted/terraform/install.sh" "$@"
  rc=$?
  rm -rf "$tmpdir"
  exit "$rc"
fi
source "$SCRIPT_DIR/../.modules/platform.sh"

DRY_RUN="${DRY_RUN:-false}"
VERBOSE="${TOOL_SHED_VERBOSE:-false}"
for arg in "$@"; do
  case "$arg" in
    --dry-run|-n) DRY_RUN=true ;;
    --verbose|-v) VERBOSE=true ;;
    --help|-h) echo "Usage: bash terraform/install.sh [--dry-run] [--verbose]"; exit 0 ;;
  esac
done

install_terraform_direct_mac() {
  command -v curl >/dev/null 2>&1 || { echo "SKIPPED: curl is required for direct terraform install." >&2; return 3; }
  command -v jq >/dev/null 2>&1 || { echo "SKIPPED: jq is required for direct terraform install." >&2; return 3; }
  command -v unzip >/dev/null 2>&1 || { echo "SKIPPED: unzip is required for direct terraform install." >&2; return 3; }

  local arch="amd64"
  [[ "$(uname -m)" != "arm64" && "$(uname -m)" != "aarch64" ]] || arch="arm64"

  local metadata version archive base sums_file expected tmpdir destination
  metadata="$(curl -fsSL https://api.github.com/repos/hashicorp/terraform/releases/latest)" || return 1
  version="$(jq -er .tag_name <<< "$metadata")" || return 1
  version="${version#v}"
  archive="terraform_${version}_darwin_${arch}.zip"
  base="https://releases.hashicorp.com/terraform/$version"

  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' RETURN

  curl -fsSL "$base/$archive" -o "$tmpdir/$archive" || return 1
  sums_file="$tmpdir/terraform_${version}_SHA256SUMS"
  curl -fsSL "$base/terraform_${version}_SHA256SUMS" -o "$sums_file" || return 1
  expected="$(awk -v file="$archive" '$2 == file { print $1 }' "$sums_file")"
  [[ -n "$expected" ]] || { echo "Unable to resolve checksum for $archive" >&2; return 1; }
  module_direct_checksum "$tmpdir/$archive" "$expected" || return 1
  unzip -q "$tmpdir/$archive" -d "$tmpdir" || return 1

  destination="/usr/local/bin/terraform"
  if [[ "$(id -u)" == 0 ]]; then
    install -m 0755 "$tmpdir/terraform" "$destination"
  elif [[ -w "$(dirname "$destination")" ]]; then
    install -m 0755 "$tmpdir/terraform" "$destination"
  elif command -v sudo >/dev/null 2>&1; then
    sudo -n install -m 0755 "$tmpdir/terraform" "$destination"
  else
    echo "SKIPPED: sudo is required to install terraform to $destination." >&2
    return 3
  fi
}

if [[ "$DRY_RUN" == true ]]; then
  echo "DRY RUN: would install terraform"
else
  found=false
  install_status=3
  while IFS=$'\t' read -r manager package source; do
    case "$MODULE_PLATFORM:$manager" in
      mac:brew-formula)
        if brew list --versions "$package" >/dev/null 2>&1; then found=true; echo "terraform is already installed."; break
        else
          if HOMEBREW_NO_AUTO_UPDATE=1 brew install "$package"; then
            found=true
            install_status=0
          elif [[ "$MODULE_PLATFORM" == mac ]]; then
            echo "Falling back to direct terraform install on macOS..."
            install_status=0
            install_terraform_direct_mac || install_status=$?
            [[ "$install_status" == 0 ]] && found=true
          else
            install_status=1
          fi
          break
        fi
        ;;
      mac:brew-cask)
        if brew list --cask --versions "$package" >/dev/null 2>&1; then found=true; echo "terraform is already installed."; break
        else HOMEBREW_NO_AUTO_UPDATE=1 brew install --cask "$package" && found=true; break; fi
        ;;
      linux:apt)
        if dpkg -s "$package" >/dev/null 2>&1 || command -v terraform >/dev/null 2>&1; then found=true; echo "terraform is already installed."; break
        else if [[ "$(id -u)" == 0 ]]; then apt-get install -y "$package"; else sudo apt-get install -y "$package"; fi && found=true; break; fi
        ;;
      windows:winget|windows:winget-store)
        if winget list --exact --id "$package" >/dev/null 2>&1 || command -v terraform >/dev/null 2>&1; then found=true; echo "terraform is already installed."; break
        else winget install --exact --id "$package" --silent --disable-interactivity --accept-source-agreements --accept-package-agreements && found=true; break; fi
        ;;
    esac
  done < <(tool_package_specs terraform)
  if [[ "$found" != true ]]; then
    if [[ "$install_status" == 3 ]]; then
      echo "SKIPPED: terraform could not be installed on $MODULE_PLATFORM with available installers." >&2
      exit 3
    fi
    echo "Failed to install terraform on $MODULE_PLATFORM." >&2
    exit 1
  fi
fi

if [[ "$DRY_RUN" != true ]] && catalog_tool_present terraform; then
  PYTHON_PACKAGE_PROFILE="${PYTHON_PACKAGE_PROFILE:-full}" GO_PACKAGE_PROFILE="${GO_PACKAGE_PROFILE:-full}" NODE_PACKAGE_PROFILE="${NODE_PACKAGE_PROFILE:-full}" tool_state_record terraform || true
fi

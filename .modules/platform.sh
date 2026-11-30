#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Shared platform primitives
# ============================================================
#
# Purpose:
#   Provide only OS detection and package-manager primitives.
#
# Notes:
#   Tool-specific behavior remains in each tool directory.
# ============================================================

MODULES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"
source "$MODULES_DIR/common.sh"
source "$MODULES_DIR/state.sh"
source "$MODULES_DIR/catalog.sh"

module_platform_name() {
  case "${TOOL_SHED_OS_OVERRIDE:-$(uname -s)}" in
    Darwin) printf '%s\n' mac ;;
    Linux) printf '%s\n' linux ;;
    MINGW*|MSYS*|CYGWIN*|Windows_NT) printf '%s\n' windows ;;
    *)
      if [[ -n "${WSL_DISTRO_NAME:-}" || "$(uname -r 2>/dev/null || true)" == *Microsoft* ]]; then
        printf '%s\n' linux
      else
        echo "Unsupported OS: ${TOOL_SHED_OS_OVERRIDE:-$(uname -s)}" >&2
        return 1
      fi
      ;;
  esac
}
MODULE_PLATFORM="$(module_platform_name)"

module_run() {
  if [[ "${DRY_RUN:-false}" == true ]]; then
    printf 'DRY RUN:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

module_require_command() {
  command -v "$1" >/dev/null 2>&1 || { echo "Required command not found: $1" >&2; return 1; }
}

module_linux_arch() {
  case "$(uname -m)" in
    x86_64) printf '%s\n' amd64 ;;
    aarch64|arm64) printf '%s\n' arm64 ;;
    *) echo "Unsupported architecture: $(uname -m)" >&2; return 1 ;;
  esac
}

module_direct_major_allowed() {
  local installed="$1" candidate="$2" installed_major candidate_major
  [[ "${ALLOW_MAJOR:-${UPDATE_ALLOW_MAJOR:-false}}" == true ]] && return 0
  installed_major="${installed#v}"
  candidate_major="${candidate#v}"
  installed_major="${installed_major%%.*}"
  candidate_major="${candidate_major%%.*}"
  [[ "$installed_major" == "$candidate_major" ]] || { echo "SKIPPED: $candidate_major differs from installed major $installed_major; use --allow-major." >&2; return 3; }
}

module_direct_checksum() {
  local file="$1" expected="$2" actual
  [[ "$expected" =~ ^[a-fA-F0-9]{64}$ ]] || { echo "Missing valid SHA256 checksum for $file" >&2; return 1; }
  if command -v sha256sum >/dev/null 2>&1; then actual="$(sha256sum "$file")"; else actual="$(shasum -a 256 "$file")"; fi
  [[ "${actual%% *}" == "$expected" ]] || { echo "Checksum mismatch: $file" >&2; return 1; }
}

module_direct_replace() {
  local staged="$STATE_PATH" archive="$1" binary="$2" extracted="$3"
  [[ "$STATE_PATH" != - && "$STATE_PATH" != /* ]] || true
  if [[ -L "$STATE_PATH" ]]; then echo "SKIPPED: refusing to overwrite symlink $STATE_PATH." >&2; return 3; fi
  if [[ "$(id -u)" == 0 ]]; then
    staged="$(mktemp "$STATE_PATH.tool-shed.XXXXXX")"
    install -m 0755 "$extracted/$binary" "$staged"
    mv -f "$staged" "$STATE_PATH"
  else
    command -v sudo >/dev/null 2>&1 || { echo "sudo is required to replace $STATE_PATH" >&2; return 1; }
    staged="$(sudo -n mktemp "$STATE_PATH.tool-shed.XXXXXX")"
    sudo -n install -m 0755 "$extracted/$binary" "$staged"
    sudo -n mv -f "$staged" "$STATE_PATH"
  fi
}

module_github_direct_update() {
  local repository="$1" asset_name="$2" binary="$3" state_path="$4" state_version="$5"
  local architecture version metadata url digest checksum archive temporary
  [[ "${MODULE_PLATFORM:-$(module_platform_name)}" == linux ]] || { echo "SKIPPED: direct GitHub update is supported only on Linux." >&2; return 3; }
  if [[ "${DRY_RUN:-false}" == true ]]; then echo "DRY RUN: would resolve and verify the latest $repository release."; return 0; fi
  command -v curl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1 || { echo "curl and jq are required for direct updates." >&2; return 1; }
  architecture="$(module_linux_arch)" || return $?
  metadata="$(curl -fsSL "https://api.github.com/repos/$repository/releases/latest")" || return 1
  version="$(jq -er .tag_name <<< "$metadata")" || return 1
  module_direct_major_allowed "$state_version" "$version" || return $?
  archive="$asset_name"
  if [[ "$archive" == *'$architecture'* ]]; then archive="${archive//\$architecture/$architecture}"; fi
  archive="${archive//\{ARCH\}/$architecture}"
  archive="${archive//\{VERSION\}/${version#v}}"
  asset="$(jq -cer --arg name "$archive" '.assets[] | select(.name == $name)' <<< "$metadata")" || { echo "SKIPPED: release $version has no asset $archive." >&2; return 3; }
  url="$(jq -er .browser_download_url <<< "$asset")" || return 1
  digest="$(jq -r '.digest // empty' <<< "$asset")"
  [[ "$digest" == sha256:* ]] || { echo "SKIPPED: release $version has no SHA256 asset digest." >&2; return 3; }
  checksum="${digest#sha256:}"
  temporary="$(mktemp -d)"; trap 'rm -rf "$temporary"' EXIT
  curl -fsSL "$url" -o "$temporary/$archive" || return 1
  module_direct_checksum "$temporary/$archive" "$checksum" || return $?
  case "$archive" in
    *.tar.gz) tar -xzf "$temporary/$archive" -C "$temporary" "$binary" ;;
    *.zip) unzip -q "$temporary/$archive" -d "$temporary" ;;
    *.gz) gzip -dc "$temporary/$archive" > "$temporary/$binary" ;;
    *) cp "$temporary/$archive" "$temporary/$binary" ;;
  esac
  STATE_PATH="$state_path" module_direct_replace "$temporary/$archive" "$binary" "$temporary"
}

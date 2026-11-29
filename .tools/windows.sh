#!/usr/bin/env bash
set -euo pipefail

update_windows() {
  update_prepare_packages "$1" "$STATE_MANAGER" || return $?
  local package status
  for package in "${UPDATE_PACKAGES[@]}"; do
    local options=(upgrade --exact --id "$package" --disable-interactivity --accept-source-agreements --accept-package-agreements)
    [[ "$STATE_SOURCE" == - ]] || options+=(--source "$STATE_SOURCE")
    status=0
    update_run winget "${options[@]}" || status=$?
    case "$status" in
      0) ;;
      43) echo "No applicable upgrade for $package." ;;
      *) return "$status" ;;
    esac
  done
}

# ============================================================
# Windows winget primitives and update support
# ============================================================
#
# Purpose:
#   Provide low-level winget helpers and update behavior for standalone
#   tool modules on native Windows 11+ and Windows-compatible shells.
#
# Notes:
#   Tool package IDs and install/uninstall behavior remain owned by each
#   standalone tool module. This file is not an operation controller or
#   package catalog.
# ============================================================

ensure_windows_pkg_manager() {
  if ! command -v winget >/dev/null 2>&1; then
    echo "winget is required for Windows installs but was not found in PATH."
    return 1
  fi
}

install_winget_if_missing() {
  local package_id="$1"
  local binary_name="${2:-$package_id}"

  if command -v "$binary_name" >/dev/null 2>&1; then
    return 0
  fi

  if winget list --exact --id "$package_id" >/dev/null 2>&1; then
    return 0
  fi

  winget install --id "$package_id" --exact --silent --disable-interactivity --accept-source-agreements --accept-package-agreements
}

install_winget_with_override_if_missing() {
  local package_id="$1"
  local override_args="$2"

  if winget list --exact --id "$package_id" >/dev/null 2>&1; then
    return 0
  fi

  winget install --id "$package_id" --exact --silent --disable-interactivity --accept-source-agreements --accept-package-agreements --override "$override_args"
}

install_winget_msstore_if_missing() {
  local package_id="$1"
  local binary_name="$2"

  if command -v "$binary_name" >/dev/null 2>&1; then
    return 0
  fi

  if winget list --exact --id "$package_id" --source msstore >/dev/null 2>&1; then
    return 0
  fi

  winget install --id "$package_id" --exact --source msstore --silent --disable-interactivity --accept-source-agreements --accept-package-agreements
}

remove_winget_if_present() {
  local package_id="$1"

  if ! winget list --exact --id "$package_id" >/dev/null 2>&1; then
    return 0
  fi

  if [[ "$DRY_RUN" == true ]]; then
    echo "DRY RUN: winget uninstall --id $package_id --exact --silent --disable-interactivity"
    return 0
  fi

  winget uninstall --id "$package_id" --exact --silent --disable-interactivity || true
}

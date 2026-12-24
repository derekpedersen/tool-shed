#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Update safety tests
# ============================================================
#
# Purpose:
#   Exercise managed updates using temporary state and mocked commands.
#
# Notes:
#   No real package manager, service, or network operation is performed.
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/.."
temporary="$(mktemp -d)"
trap 'rm -rf "$temporary"' EXIT
export HOME="$temporary/home"
export TOOL_SHED_STATE_DIR="$temporary/state"
export TOOL_SHED_LOG_DIR="$temporary/logs"
export TOOL_SHED_OS_OVERRIDE=Linux
export MOCK_LOG="$temporary/commands"
export MOCK_INSTALLED='jq curl'
export MOCK_VERSION=1.6.0 MOCK_CANDIDATE=1.7.0
unset BASH_ENV TOOL_SHED_UPDATE_INTERNAL
mkdir -p "$HOME"
touch "$MOCK_LOG"

id() { if [[ "${1:-}" == -u ]]; then echo 0; else command id "$@"; fi; }
jq() { echo jq-1.6.0; }
curl() {
  if [[ -n "${MOCK_BOOTSTRAP_ARCHIVE:-}" ]]; then
    case "${2:-}" in
      */.scripts/common.sh) cp "$MOCK_REPO_ROOT/.scripts/common.sh" "${!#}"; return ;;
      */.scripts/list.sh) cp "$MOCK_REPO_ROOT/.scripts/list.sh" "${!#}"; return ;;
      */.scripts/update.sh) cp "$MOCK_REPO_ROOT/.scripts/update.sh" "${!#}"; return ;;
      */.scripts/uninstall.sh) cp "$MOCK_REPO_ROOT/.scripts/uninstall.sh" "${!#}"; return ;;
    esac
    case "${MOCK_BOOTSTRAP_MODE:-success}" in
      success) cp "$MOCK_BOOTSTRAP_ARCHIVE" "${!#}" ;;
      fail) return 22 ;;
      *) printf 'not a gzip archive' > "${!#}" ;;
    esac
  elif [[ "${1:-}" == --version ]]; then
    echo 'curl 1.6.0'
  elif [[ "${MOCK_DOWNLOADS:-false}" == true ]]; then
    case "$2" in
      */stable.txt) echo v1.7.0 ;;
      *.sha256) printf '%064d\n' 0 ;;
      *) printf 'corrupt release' > "$4" ;;
    esac
  else
    echo "Unexpected network call: $*" >&2
    return 99
  fi
}
dpkg-query() {
  local package="${!#}"
  [[ " $MOCK_INSTALLED " == *" $package "* ]] || return 1
  if [[ "$*" == *db:Status-Status* ]]; then
    printf installed
  else
    printf '%s' "$MOCK_VERSION"
  fi
}
apt-cache() { printf '  Candidate: %s\n' "$MOCK_CANDIDATE"; }
apt-mark() { printf '%s' "${MOCK_HELD:-}"; }
apt-get() {
  printf '%s\n' "$*" >> "$MOCK_LOG"
  [[ "$*" != *"${MOCK_FAIL_TOOL:-__never__}"* ]]
}
install() { echo 'Unexpected binary installation' >> "$MOCK_LOG"; return 99; }
export -f id jq curl dpkg-query apt-cache apt-mark apt-get install

export TOOL_SHED_NO_PROMPT=1
source .modules/catalog.sh
source .modules/state.sh

echo 'Testing piped list and adoption bootstrap'
export MOCK_REPO_ROOT="$PWD"
mkdir -p "$temporary/remote-fixture/tool-shed" "$temporary/remote-outside" "$temporary/remote-tmp"
cp -R .scripts .modules .config "$temporary/remote-fixture/tool-shed/"
tar -czf "$temporary/remote-fixture.tar.gz" -C "$temporary/remote-fixture" tool-shed
output="$(cd "$temporary/remote-outside" && TMPDIR="$temporary/remote-tmp" MOCK_BOOTSTRAP_ARCHIVE="$temporary/remote-fixture.tar.gz" bash -s -- --runtime shell jq < "$MOCK_REPO_ROOT/list.sh" 2>&1)"
[[ "$output" == *'jq '* && "$output" == *'unmanaged'* ]]
output="$(cd "$temporary/remote-outside" && TMPDIR="$temporary/remote-tmp" MOCK_BOOTSTRAP_ARCHIVE="$temporary/remote-fixture.tar.gz" bash -s -- --runtime shell --adopt all --dry-run < "$MOCK_REPO_ROOT/update.sh" 2>&1)"
[[ "$output" == *'DRY RUN: would adopt jq'* && "$output" == *'Summary:'* ]]
[[ ! -e "$TOOL_SHED_STATE_DIR" && ! -e "$TOOL_SHED_LOG_DIR" ]]
[[ -z "$(find "$temporary/remote-tmp" -mindepth 1 -print -quit)" ]]

echo 'Testing read-only adoption and empty state'
output="$(bash update.sh --runtime shell --dry-run)"
[[ "$output" == *'No managed tools recorded'* || "$output" == *'Leaving unmanaged tools alone.'* ]]
bash update.sh --runtime shell --adopt jq --dry-run
[[ ! -e "$TOOL_SHED_STATE_DIR" ]]
[[ ! -e "$TOOL_SHED_LOG_DIR" ]]
[[ ! -s "$MOCK_LOG" ]]
if bash update.sh --runtime shell --adopt >/dev/null 2>&1; then exit 1; fi
if bash update.sh --runtime shell ../escape --dry-run >/dev/null 2>&1; then exit 1; fi

echo 'Testing unmanaged adoption prompt'
output="$(TOOL_SHED_NO_PROMPT=0 TOOL_SHED_STATE_DIR="$temporary/unmanaged-prompt-state" TOOL_SHED_LOG_DIR="$temporary/unmanaged-prompt-logs" MOCK_INSTALLED='jq' TOOL_SHED_FORCE_PROMPT=1 bash update.sh --runtime shell <<< '' 2>&1)"
[[ "$output" == *'Detected unmanaged installed tools'* ]]
[[ "$output" == *'Adopted: jq'* ]]
[[ -f "$temporary/unmanaged-prompt-state/tools/jq" ]]

echo 'Testing declined and non-interactive adoption'
output="$(TOOL_SHED_NO_PROMPT=0 TOOL_SHED_STATE_DIR="$temporary/declined-state" TOOL_SHED_LOG_DIR="$temporary/declined-logs" MOCK_INSTALLED='jq' TOOL_SHED_FORCE_PROMPT=1 bash update.sh --runtime shell <<< 'n' 2>&1)"
[[ "$output" == *'Leaving unmanaged tools alone.'* ]]
[[ ! -e "$temporary/declined-state" && ! -e "$temporary/declined-logs" ]]
output="$(TOOL_SHED_NO_PROMPT=1 TOOL_SHED_STATE_DIR="$temporary/noninteractive-state" TOOL_SHED_LOG_DIR="$temporary/noninteractive-logs" MOCK_INSTALLED='jq' TOOL_SHED_FORCE_PROMPT=1 bash update.sh --runtime shell <<< '' 2>&1)"
[[ "$output" == *'Leaving unmanaged tools alone.'* ]]
[[ ! -e "$temporary/noninteractive-state" && ! -e "$temporary/noninteractive-logs" ]]

echo 'Testing dry-run adoption prompt'
output="$(TOOL_SHED_NO_PROMPT=0 TOOL_SHED_STATE_DIR="$temporary/update-preview-state" TOOL_SHED_LOG_DIR="$temporary/update-preview-logs" MOCK_INSTALLED='jq' TOOL_SHED_FORCE_PROMPT=1 bash update.sh --runtime shell --dry-run <<< '' 2>&1)"
[[ "$output" == *'DRY RUN: would adopt jq'* ]]
[[ ! -e "$temporary/update-preview-state" && ! -e "$temporary/update-preview-logs" ]]

echo 'Testing explicit target update without adoption prompt'
mkdir -p "$temporary/update-prompt-state/tools"
printf 'apt\tjq\t-\tnone\t/usr/bin/jq\t1.6.0\n' > "$temporary/update-prompt-state/tools/jq"
output="$(TOOL_SHED_NO_PROMPT=0 TOOL_SHED_STATE_DIR="$temporary/update-prompt-state" TOOL_SHED_LOG_DIR="$temporary/update-prompt-logs" MOCK_LOG="$temporary/update-prompt-commands" MOCK_INSTALLED='jq curl' TOOL_SHED_FORCE_PROMPT=1 bash update.sh --runtime shell jq <<< 'y' 2>&1)"
[[ "$output" == *'==> jq'* ]]
[[ "$output" == *'1 successful'* ]]
[[ "$output" != *'Detected unmanaged installed tools'* ]]

echo 'Testing install-path adoption prompt'
output="$(TOOL_SHED_NO_PROMPT=0 TOOL_SHED_STATE_DIR="$temporary/install-prompt-state" TOOL_SHED_LOG_DIR="$temporary/install-prompt-logs" MOCK_INSTALLED='jq' TOOL_SHED_FORCE_PROMPT=1 bash .scripts/install.sh jq --dry-run <<< $'n\ny\n' 2>&1)"
[[ "$output" == *'Detected unmanaged installed tools'* ]]
[[ "$output" == *'DRY RUN: would adopt jq'* ]]
[[ ! -e "$temporary/install-prompt-state" && ! -e "$temporary/install-prompt-logs" ]]

echo 'Testing non-interactive install prompt suppression'
output="$(TOOL_SHED_NO_PROMPT=1 TOOL_SHED_STATE_DIR="$temporary/no-prompt-install-state" TOOL_SHED_LOG_DIR="$temporary/no-prompt-install-logs" bash .scripts/install.sh full --dry-run 2>&1)"
[[ "$output" != *'Mode [1]:'* ]]
[[ "$output" != *'Select the modules to enable'* ]]
[[ "$output" == *'Summary:'* ]]

echo 'Testing successful adoption and state metadata'
bash update.sh --runtime shell --adopt jq curl
tool_state_read jq
[[ "$STATE_MANAGER" == apt && "$STATE_PACKAGE" == jq && "$STATE_VERSION" == "$MOCK_VERSION" ]]
[[ ! -s "$MOCK_LOG" ]]

echo 'Testing installed-only selection, deduplication, and one metadata refresh'
output="$(bash update.sh --runtime shell cloud jq curl)"
[[ "$output" == *'Summary:'* && "$output" == *'0 failed'* ]]
[[ "$(grep -c '^update$' "$MOCK_LOG")" == 1 ]]
[[ "$(grep -c -- '-- curl$' "$MOCK_LOG")" == 1 ]]
[[ "$(wc -l < "$MOCK_LOG")" -ge 2 ]]

echo 'Testing default selection and write-free managed dry runs'
before="$(cksum "$TOOL_SHED_STATE_DIR/tools/jq")"
output="$(bash jq/update.sh --dry-run)"
[[ "$output" == *'Summary:'* && "$output" == *'0 failed'* ]]
[[ "$(cksum "$TOOL_SHED_STATE_DIR/tools/jq")" == "$before" ]]
[[ "$(wc -l < "$MOCK_LOG")" -ge 2 ]]
output="$(bash update.sh --runtime shell --dry-run)"
[[ "$output" == *'Summary:'* && "$output" == *'0 failed'* ]]

echo 'Testing missing installations and changed executable paths'
output="$(MOCK_INSTALLED='' bash jq/update.sh --dry-run)"
[[ "$output" == *'source no longer matches'* || "$output" == *'executable changed'* ]]
printf 'apt\tjq\t-\tnone\t/changed/jq\t1.6.0\n' > "$TOOL_SHED_STATE_DIR/tools/jq"
output="$(bash jq/update.sh --dry-run)"
[[ "$output" == *'executable changed'* ]]
tool_state_record jq

echo 'Testing package holds, local pins, and major-version restrictions'
output="$(MOCK_HELD=jq bash jq/update.sh --dry-run)"
[[ "$output" == *'is held'* ]]
mkdir -p "$TOOL_SHED_STATE_DIR/pins"
touch "$TOOL_SHED_STATE_DIR/pins/jq"
output="$(bash jq/update.sh --dry-run)"
[[ "$output" == *'is pinned'* ]]
rm "$TOOL_SHED_STATE_DIR/pins/jq"
output="$(MOCK_CANDIDATE=2.0.0 bash jq/update.sh)"
[[ "$output" == *'requires --allow-major'* ]]
output="$(MOCK_CANDIDATE=2.0.0 bash jq/update.sh --allow-major)"
[[ "$output" == *'1 successful'* ]]

echo 'Testing continuation and nonzero status after partial failures'
status=0
output="$(MOCK_FAIL_TOOL=curl bash update.sh --runtime shell curl jq)" || status=$?
[[ "$status" == 1 ]]
[[ "$output" == *'1 successful, 0 skipped, 1 failed'* ]]

echo 'Testing service confirmation and configuration preservation'
printf 'apt\tpostgresql\t-\tnone\t-\t1.6.0\n' > "$TOOL_SHED_STATE_DIR/tools/postgres"
output="$(MOCK_INSTALLED=postgresql bash postgres/update.sh --dry-run)"
[[ "$output" == *'requires --include-services --yes'* ]]
output="$(MOCK_INSTALLED=postgresql bash postgres/update.sh --dry-run --include-services --yes)"
[[ "$output" == *'1 successful'* ]]
output="$(bash identity/update.sh --dry-run)"
[[ "$output" == *'credentials are unchanged'* ]]

echo 'Testing corrupt binary downloads fail before installation'
printf 'direct\t-\t-\tnone\t/usr/local/bin/kubectl\tv1.6.0\n' > "$TOOL_SHED_STATE_DIR/tools/kubectl"
status=0
MOCK_DOWNLOADS=true bash kubectl/update.sh > "$temporary/download-output" 2>&1 || status=$?
[[ "$status" != 0 ]]
grep -Fq 'Checksum mismatch' "$temporary/download-output"
if grep -Fq 'Unexpected binary installation' "$MOCK_LOG"; then exit 1; fi

echo 'Testing recorded profiles, state cleanup, and dry-run cleanup guards'
MOCK_INSTALLED='python3' PYTHON_PACKAGE_PROFILE=ai tool_state_record python3
tool_state_read python3
[[ "$STATE_PROFILE" == ai ]]
DRY_RUN=true tool_state_remove python3
tool_state_has python3
tool_state_remove python3
! tool_state_has python3
DRY_RUN=true tool_state_record_bundle cloud
[[ ! -e "$TOOL_SHED_STATE_DIR/bundles" ]]
tool_state_record_bundle cloud
grep -Fxq jq "$TOOL_SHED_STATE_DIR/bundles/cloud"
tool_state_record_bundle software-developer
grep -Fxq jq "$TOOL_SHED_STATE_DIR/bundles/software-developer"

echo 'Testing every installable module has a read-only update entrypoint'
for module in */install.sh; do
  test -f "${module%/install.sh}/update.sh"
done
for bundle in full cloud services ai software-developer data-science all; do
  bash update.sh --runtime shell "$bundle" --dry-run > /dev/null
done

echo 'Testing every installable module across install, list, update, and uninstall'
for module in */install.sh; do
  tool="${module%/install.sh}"
  bash .scripts/install.sh "$tool" --dry-run > /dev/null
  bash .scripts/install.sh "$tool" --dry-run --verbose > /dev/null
  bash .scripts/list.sh "$tool" > /dev/null
  bash .scripts/update.sh "$tool" --dry-run > /dev/null
  bash .scripts/update.sh "$tool" --dry-run --verbose > /dev/null
  bash .scripts/uninstall.sh "$tool" --dry-run > /dev/null
  bash .scripts/uninstall.sh "$tool" --dry-run --verbose > /dev/null
done
bash .scripts/list.sh all > /dev/null

echo 'Testing direct binary updater dry-run dispatch'
mkdir -p "$temporary/bin"
for tool in kind stern kubeseal terraform tflint k9s trivy; do
  ln -sf "$(type -P true)" "$temporary/bin/$tool"
  printf 'direct\t-\t-\tnone\t-\t1.0.0\n' > "$TOOL_SHED_STATE_DIR/tools/$tool"
  output="$(PATH="$temporary/bin:$PATH" bash .scripts/update.sh "$tool" --dry-run)"
  [[ "$output" == *"would resolve an allowed $tool release"* ]]
done

echo 'Testing install state hooks without executing real installers'

export FAILED_INSTALL_RECORD="$temporary/failed-install-record"
status=0
bash -euo pipefail -c '
  source .modules/catalog.sh
  source .modules/state.sh
  module_install_impl() { false; echo unexpected > "$FAILED_INSTALL_RECORD"; }
  tool_state_record() { echo unexpected > "$FAILED_INSTALL_RECORD"; }
  module_install jq
' || status=$?
[[ "$status" != 0 && ! -e "$FAILED_INSTALL_RECORD" ]]


echo 'Testing standalone list inventory and updater independence'
output="$(TOOL_SHED_STATE_DIR="$temporary/list-state" bash list.sh jq)"
[[ "$output" == *'jq '* && "$output" == *'unmanaged'* ]]
output="$(TOOL_SHED_STATE_DIR="$temporary/list-state" bash .scripts/update.sh --list jq)"
[[ "$output" == *'jq '* && "$output" == *'unmanaged'* ]]
if bash list.sh ../escape >/dev/null 2>&1; then exit 1; fi
if bash list.sh jq --adopt >/dev/null 2>&1; then exit 1; fi
[[ ! -e "$TOOL_SHED_STATE_DIR/update.lock" ]]

echo 'Testing version-probe failure falls back to installed package metadata'
(
  source .modules/catalog.sh
  jq() { echo 'invalid version output'; return 1; }
  tool_package_specs() { printf 'apt\tjq\n'; }
  catalog_package_installed() { return 0; }
  catalog_package_version() { echo 1.7.2; }
  [[ "$(catalog_tool_installed_version jq)" == 1.7.2 ]]
  catalog_package_version() { :; }
  [[ "$(catalog_tool_installed_version jq)" == unknown ]]
)

echo 'Testing remote-style bootstrap from piped root scripts'
export TOOL_SHED_REPO=example/tool-shed TOOL_SHED_REF=test-ref
export MOCK_BOOTSTRAP_ARCHIVE="$temporary/tool-shed.tar.gz"
cp list.sh "$temporary/archive/tool-shed/list.sh"
cp update.sh "$temporary/archive/tool-shed/update.sh"
cp uninstall.sh "$temporary/archive/tool-shed/uninstall.sh"
mkdir -p "$temporary/archive/tool-shed/jq"
cp jq/uninstall.sh "$temporary/archive/tool-shed/jq/uninstall.sh"
tar -czf "$MOCK_BOOTSTRAP_ARCHIVE" -C "$temporary/archive" tool-shed
mkdir -p "$temporary/outside" "$temporary/bootstrap-tmp"
export TMPDIR="$temporary/bootstrap-tmp"
output="$(cd "$temporary/outside" && TOOL_SHED_STATE_DIR="$temporary/list-state" bash -s -- jq < "$SCRIPT_DIR/../list.sh")"
[[ "$output" == *'jq '* && "$output" == *'unmanaged'* ]]
[[ -z "$(find "$TMPDIR" -mindepth 1 -print -quit)" ]]
output="$(cd "$temporary/outside" && TOOL_SHED_STATE_DIR="$temporary/remote-state" bash -s -- --dry-run < "$SCRIPT_DIR/../update.sh")"
[[ "$output" == *'No managed tools recorded'* ]]
[[ -z "$(find "$TMPDIR" -mindepth 1 -print -quit)" ]]
output="$(cd "$temporary/outside" && TOOL_SHED_OS_OVERRIDE=Linux bash -s -- jq --dry-run < "$SCRIPT_DIR/../uninstall.sh")"
[[ "$output" == *'would uninstall jq'* ]]
[[ -z "$(find "$TMPDIR" -mindepth 1 -print -quit)" ]]

echo 'Testing root uninstall requires an explicit target'
status=0
output="$(cd "$temporary/outside" && bash -s -- --dry-run < "$SCRIPT_DIR/../uninstall.sh" 2>&1)" || status=$?
[[ "$status" == 2 && "$output" == *'explicit uninstall target is required'* ]]
[[ -z "$(find "$TMPDIR" -mindepth 1 -print -quit)" ]]

echo 'Testing remote bootstrap error and exit handling'
status=0
output="$(cd "$temporary/outside" && MOCK_BOOTSTRAP_MODE=fail bash -s -- jq < "$SCRIPT_DIR/../list.sh" 2>&1)" || status=$?
[[ "$status" != 0 ]]
status=0
output="$(cd "$temporary/outside" && MOCK_BOOTSTRAP_MODE=invalid bash -s -- jq < "$SCRIPT_DIR/../list.sh" 2>&1)" || status=$?
[[ "$status" != 0 && "$output" == *'Could not extract'* ]]
[[ -z "$(find "$TMPDIR" -mindepth 1 -print -quit)" ]]
status=0
output="$(cd "$temporary/outside" && TOOL_SHED_BOOTSTRAPPED=1 bash -s -- jq < "$SCRIPT_DIR/../list.sh" 2>&1)" || status=$?
[[ "$status" != 0 && "$output" == *'missing after bootstrap'* ]]
[[ -z "$(find "$TMPDIR" -mindepth 1 -print -quit)" ]]
status=0
output="$(cd "$temporary/outside" && bash -s -- unknown-tool < "$SCRIPT_DIR/../list.sh" 2>&1)" || status=$?
[[ "$status" == 2 && "$output" == *'Unsupported list target'* ]]
[[ -z "$(find "$TMPDIR" -mindepth 1 -print -quit)" ]]

echo 'Update safety tests passed.'
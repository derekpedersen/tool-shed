# Tool Compatibility Bench

Compatibility platform and Windows support for the repository's standalone tool modules.

This folder contains macOS, Linux, and Windows primitives, PowerShell entrypoints, catalog/manifest export utilities, and update regression tooling. It does not contain canonical Bash install, uninstall, update, or list controllers.

Canonical shell operations live under `.scripts/`, shared catalog/state/platform support lives under `.modules/`, and each tool package lives in a repo-root directory such as `docker/`, `kubectl/`, `aws/`, `gcloud/`, or `git/`.

Root script layout:

- Root `install.sh`, `list.sh`, `update.sh`, and `uninstall.sh` are runtime selectors.
- Shell-only root behavior lives under `.scripts/`.
- Runtime selectors dispatch to Go or shell paths and preserve fallback safety semantics.
- Standalone tool modules own their install, uninstall, and update behavior.
- `.tools/macos.sh`, `.tools/linux.sh`, `.tools/windows.sh` supply compatibility primitives only.
- When `--runtime go` is selected, wrappers try local binaries first, then download the matching prebuilt binary for the detected OS/arch, and only then fall back to shell mode.
- If a cached Go binary is stale and lacks modern global runtime flags, wrappers force-refresh that cached binary once before invoking legacy compatibility fallback.
- Maintainers: after changing `.cmd/tool-shed`, run `make toolshed-release` and commit `.bin/tool-shed/*` (including `SHA256SUMS`) before merging.

Canonical bundle names are defined in `.modules/common.sh` and intentionally limited to:

- `full` (default)
- `cloud`
- `services`
- `ai`
- `software-developer`
- `data-science`

## Files

- `macos.sh`: macOS compatibility primitives used by tool modules.
- `linux.sh`: Linux compatibility primitives used by tool modules.
- `windows.sh`: Windows compatibility primitives used by tool modules and PowerShell entrypoints.
- `install.ps1` / `uninstall.ps1`: PowerShell entrypoints for Windows operations.
- `update.ps1`: PowerShell entrypoint for the canonical shell updater.
- `export-catalog.sh` / `export-manifest.sh`: generated catalog and manifest exports.
- `update-test.sh`: isolated update regression tests, run by `make test-updates`.

Canonical Bash operations are not implemented here:

- `.scripts/install.sh`
- `.scripts/uninstall.sh`
- `.scripts/update.sh`
- `.scripts/list.sh`

# AGENTS.md

## Overview
This repository contains a tool shed of bash helper modules, local developer install scripts, and small operational automation for macOS and Debian-based Linux environments.

## Principles
- Keep automation safe to rerun.
- Favor explicit, readable shell code over clever or opaque patterns.
- Keep OS-specific logic separate from the controller logic.
- Prefer bundle-based install flows and expose those names clearly in usage output.
- Treat destructive tooling as opt-in and confirm before deletion or cleanup.

## File layout
- Root `install.sh`, `list.sh`, `update.sh`, and `uninstall.sh`: runtime selectors.
- `.scripts/`: canonical Bash operations and bootstrap helpers.
- `.modules/`: shared catalog, state, platform, and package support.
- `<tool>/`: standalone tool packages and module-specific documentation.
- `.tools/`: compatibility platform primitives, catalog/manifest exports, and tests.
- `.bash/`: Bash helper installation and helper modules.
- `.services/`: local Docker Compose infrastructure.
- `.cmd/`: Go runtime source; `.bin/`: published Go artifacts; `.config/`: generated catalog exports.
- `helm/`, `Makefile`, `Jenkinsfile`, and `README.md`: their respective Helm, build, CI, and public documentation domains.

## Comment and documentation conventions
- Use the project header format shown in existing scripts.
- Keep comments short and purpose-oriented.
- Update documentation when bundle names, tool names, or helper behavior change.

README format standard:
- Keep module READMEs concise and predictable using this section order:
	1. short intro paragraph,
	2. "Why this tool" bullets,
	3. "Files" list,
	4. "Usage" examples,
	5. "Notes" for platform and safety behavior.
- Use canonical bundle names only: `full`, `cloud`, `services`, `ai`, `software-developer`, `data-science`.
- Root-runtime docs must reflect current behavior: root wrappers are runtime selectors, `.scripts/` contains shell-only wrappers, and Go runtime attempts matching prebuilt binary download before shell fallback.
- Keep examples copy-paste ready (`bash ...` / `curl ... | bash -s -- ...`) and avoid stale paths or renamed script references.

## Shell guidelines
- Use `set -euo pipefail` where appropriate.
- Validate user input and provide helpful usage text.
- Check for command availability before installation or execution.
- Prefer idempotent installation logic so rerunning scripts does not duplicate profile entries or reinstall packages unnecessarily.

## AI / automation guidance
- Keep changes consistent with the current repo patterns.
- Do not add hidden magic; prefer discoverable names and straightforward behavior.
- Update both bundle definitions and user-facing usage output when adding or changing install options.
- Prefer adding new CI and validation behavior to `Makefile` targets first, then have `Jenkinsfile` call those targets.
- Keep `build` for fast validation and `test` for installer smoke checks, including install and uninstall dry-run coverage.
- Preserve compatibility with macOS and Debian-based Linux unless specifically directed otherwise.

## Directory ownership

Use these boundaries as the source of truth when adding or moving code:

| Location | Owns | Must not own |
| --- | --- | --- |
| Root `install.sh`, `list.sh`, `update.sh`, `uninstall.sh` | Runtime selection and bootstrap dispatch to Shell or Go. | Catalog implementation, bundle expansion, state, or direct tool behavior. |
| Root `install.ps1`, `list.ps1`, `update.ps1`, `uninstall.ps1` | Windows PowerShell routing to canonical `.scripts/` Bash operations. | Catalog implementation, bundle expansion, or direct package behavior. |
| `.scripts/` | Canonical Bash operation implementations: install, uninstall, update, adoption, list, update runtime/download, and Shell bootstrap helpers. | OS-specific package implementations or a second copy of tool operations. |
| `.modules/` | Minimal shared Shell support: catalog and bundle semantics, state, platform detection, common primitives, and package-profile support. | Reimplemented install/list/update/uninstall controllers or platform-only tool logic. |
| `<tool>/` | A tool package's standalone `install.sh`, `uninstall.sh`, `update.sh`, optional `bash.sh`, Windows wrappers, and README. | Delegation back through `.scripts/` or `.tools/` operation controllers. |
| `.tools/` | macOS/Linux/Windows compatibility primitives, catalog/manifest exports, and tests. | Canonical Bash install/list/update/uninstall controllers or duplicate runtimes. |
| `.bash/` | Bash helper discovery/loading and installation of helper integration into a user's shell profile. | Tool package installation, state, bundles, or update orchestration. |
| `.services/` | Docker Compose local infrastructure and lifecycle scripts. | Tool catalog/state or developer-tool installation. |
| `.cmd/` | Go CLI entrypoints and internal packages for the Go runtime. | Published binaries or Shell operation implementations. |
| `.bin/` | Committed prebuilt Go binaries and `SHA256SUMS`. | Go source or hand-maintained Shell runtime code. |
| `.config/` | Generated catalog and bundle JSON exports. | Runtime source or hand-maintained controller state. |
| `.github/` | GitHub automation and repository instruction pointers. | Shell or Go runtime implementations. |
| `.vscode/` | Workspace/editor configuration. | Runtime code, build policy, or CI logic. |
| `.git/` | Git metadata maintained by Git. | Project source or manually maintained documentation. |
| `helm/` | Helm-specific scripts and chart fixtures. | General tool installation state or bundle controllers. |
| `Makefile` / `Jenkinsfile` | Build/test entrypoints and CI orchestration. Jenkins should call Make targets rather than duplicate test logic. | Tool-specific implementation that belongs in a module or runtime. |
| `README.md` | Public usage, catalog, runtime, and release documentation. | Replacing `AGENTS.md` as the agent contract. |

The canonical dependency direction is:

- Root runtime selectors dispatch to `.scripts/` for Shell or `.cmd/` for Go.
- `.scripts/` orchestrates operations, sources reusable `.modules/` support, and invokes standalone `<tool>/` scripts.
- Standalone `<tool>/` scripts may source `.modules/` and compatibility platform primitives, but may not round-trip through central `.scripts/` or `.tools/` operation controllers.
- `.tools/macos.sh`, `.tools/linux.sh`, and `.tools/windows.sh` are compatibility platform primitives, not control planes.
- `.services/` is independent from tool installation and update state.

Anti-duplication rules:

- There must be only one implementation of Bash install, uninstall, update, and list behavior: `.scripts/` owns the central Bash operations.
- `.modules/` may hold shared functions and data, but not a second operation controller.
- `.tools/` may have platform and PowerShell helpers, but no duplicate shell operation entrypoints or update/download runtimes.
- Tool modules must remain usable from a repository checkout and through the repository's remote bootstrap flow.
- Preserve canonical bundle names: `full`, `cloud`, `services`, `ai`, `software-developer`, `data-science`.

Adding or moving code:

- Bundle, alias, catalog, state, or package-profile behavior → `.modules/`.
- Shell operation orchestration or bootstrap behavior → `.scripts/`.
- macOS/Linux/Windows package or removal primitives → `.tools/<platform>.sh` or the appropriate `.ps1` wrapper.
- Tool-specific install, uninstall, update, helper, or documentation behavior → `<tool>/`.
- Local Compose service behavior → `.services/`.
- Go runtime behavior → `.cmd/`; regenerate and commit matching published artifacts in `.bin/` after runtime changes.
- Catalog and bundle JSON exports → `.config/` via generated/export tooling, keeping source definitions synchronized.

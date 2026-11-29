# Copilot instructions for this repo

The canonical repository contract is `AGENTS.md` at the workspace root. Follow it for directory ownership, coding conventions, documentation format, and validation requirements.

## Repo-specific priorities

- Prefer clear, readable Bash with `set -euo pipefail` where appropriate.
- Preserve standalone tool module behavior and safe dry-run semantics.
- Keep shell operations in `.scripts/`, shared support in `.modules/`, and platform/package behavior in standalone tool directories.
- Keep bundle names, module documentation, and usage output synchronized.
- Prefer `Makefile` targets for build/test behavior and keep Jenkins orchestration delegated to those targets.

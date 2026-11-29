# direnv

direnv loads and unloads environment variables automatically based on the current directory. Official site: https://direnv.net/

## What it is used for

- Loading project-specific environment variables automatically
- Keeping local dev environments consistent per repository
- Simplifying `.envrc`-based developer workflows
- Reducing manual shell export setup across projects

## Files

- install.sh: install direnv directly for the direnv module
- uninstall.sh: uninstall direnv directly for the direnv module
- update.sh: update direnv using the standalone module updater
- install.ps1: install direnv through the Windows root entrypoint
- uninstall.ps1: uninstall direnv through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh direnv
bash ./.scripts/uninstall.sh direnv
bash ./.scripts/update.sh direnv
bash direnv/update.sh
```

On Windows PowerShell:

```powershell
.\direnv\install.ps1
.\direnv\uninstall.ps1
```
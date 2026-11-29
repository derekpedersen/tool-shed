# ripgrep

ripgrep (`rg`) is a fast text-search tool for code and files, designed for developer workflows and large repos. Official site: https://github.com/BurntSushi/ripgrep

## What it is used for

- Searching code and text quickly across large repositories
- Finding symbols, strings, and file patterns in local projects
- Supporting fast shell-based code navigation and debugging
- Replacing slower, heavier search tools in dev workflows

## Files

- install.sh: install ripgrep directly for the ripgrep module
- uninstall.sh: uninstall ripgrep directly for the ripgrep module
- update.sh: update ripgrep using the standalone module updater
- install.ps1: install ripgrep through the Windows root entrypoint
- uninstall.ps1: uninstall ripgrep through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/update.sh rg
bash ./.scripts/uninstall.sh rg
bash rg/update.sh
```

On Windows PowerShell:

```powershell
.\rg\install.ps1
.\rg\uninstall.ps1
```
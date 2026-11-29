# eza

eza is a modern, feature-rich replacement for the standard Unix `ls` command. Official site: https://github.com/eza-community/eza

## What it is used for

- Listing files with rich formatting and human-readable output
- Improving terminal navigation and file inspection workflows
- Providing a modern `ls` alternative for developer shell use
- Supporting local filesystem exploration with better defaults

## Files

- install.sh: install eza directly for the eza module
- uninstall.sh: uninstall eza directly for the eza module
- update.sh: update eza using the standalone module updater
- install.ps1: install eza through the Windows root entrypoint
- uninstall.ps1: uninstall eza through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh eza
bash ./.scripts/uninstall.sh eza
bash ./.scripts/update.sh eza
```

Standalone update:

```bash
bash eza/update.sh
```

On Windows PowerShell:

```powershell
.\eza\install.ps1
.\eza\uninstall.ps1
```
# nvm

nvm is a Node version manager that lets you install and switch between multiple Node.js runtime versions on the same machine. Official site: https://github.com/nvm-sh/nvm

## What it is used for

- Installing and switching between Node.js versions locally
- Matching project runtime requirements across different repos
- Supporting frontend and backend tooling on a single workstation
- Keeping Node development environments predictable and reproducible

## Files

- install.sh: install nvm directly for the nvm module
- uninstall.sh: uninstall nvm directly for the nvm module
- install.windows.ps1: PowerShell wrapper for nvm installation on Windows
- update.sh: update nvm using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for nvm uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh nvm
bash ./.scripts/uninstall.sh nvm
bash nvm/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./nvm/install.windows.ps1
pwsh ./nvm/uninstall.windows.ps1
```


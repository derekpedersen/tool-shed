# Git Config Helpers

This module provides Git configuration helpers for standard local developer setup and shell convenience patterns. Official site: https://git-scm.com/

## What it is used for

- Applying shared Git identity and alias conventions
- Automating common developer Git configuration tasks
- Keeping repo setup consistent across local environments
- Supporting a faster bootstrap for new dev machines

## Files

- update.sh: update git configuration through the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for git configuration removal

## Usage

From repo root:

```bash
bash ./.scripts/install.sh git-config
bash ./.scripts/uninstall.sh git-config
bash git-config/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./git-config/install.windows.ps1
pwsh ./git-config/uninstall.windows.ps1
```


# Identity Helpers

This module provides identity-focused shell patterns and local auth-related helper setup for developer environments. Official docs: https://openid.net/

## What it is used for

- Supporting identity and authentication helper workflows
- Organizing local auth configuration patterns in shell environments
- Keeping developer access setup consistent across machines
- Providing a discoverable home for identity-related automation helpers

## Files

- update.sh: update identity tools using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for identity tool uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh identity
bash ./.scripts/uninstall.sh identity
bash identity/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./identity/install.windows.ps1
pwsh ./identity/uninstall.windows.ps1
```


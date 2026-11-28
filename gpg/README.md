# GPG

GPG is a cryptography tool for signing, encrypting, and managing keys used to verify identity and protect data. Official site: https://gnupg.org/

## What it is used for

- Creating and managing GPG keys for secure signing
- Signing Git commits and tags
- Encrypting and decrypting files in local workflows
- Supporting secure developer identity and trust practices

## Files

- install.sh: install GPG directly for the gpg module
- uninstall.sh: uninstall GPG directly for the gpg module
- install.windows.ps1: PowerShell wrapper for GPG installation on Windows
- update.sh: update GPG tools using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for GPG uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh gpg
bash ./.scripts/uninstall.sh gpg
bash gpg/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./gpg/install.windows.ps1
pwsh ./gpg/uninstall.windows.ps1
```


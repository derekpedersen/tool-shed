# Git Signing

Git signing adds commit and tag verification through cryptographic keys, helping provide trust and authenticity for version control workflows. Official docs: https://git-scm.com/book/en/v2/Git-Tools-Signing-Your-Work

## What it is used for

- Signing Git commits and tags with a GPG or SSH key
- Verifying code provenance in team workflows
- Supporting secure repository and release practices
- Improving trust signals in collaborative development

## Files

- install.sh: install the Git signing helper directly for the git-signing module
- uninstall.sh: uninstall the Git signing helper directly for the git-signing module
- install.windows.ps1: PowerShell wrapper for Git signing helper installation on Windows
- update.sh: update git signing tools using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for git signing uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh git-signing
bash ./.scripts/uninstall.sh git-signing
bash git-signing/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./git-signing/install.windows.ps1
pwsh ./git-signing/uninstall.windows.ps1
```


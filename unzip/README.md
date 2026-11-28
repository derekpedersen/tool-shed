# unzip

unzip is a utility for extracting files from ZIP archives, commonly used for package installation and local artifact management. Official site: https://www.gnu.org/software/unzip/

## What it is used for

- Extracting packaged software and archives
- Unpacking downloaded artifacts during local setup
- Working with portable zip bundles and release files
- Supporting lightweight file extraction in dev workflows

## Files

- update.sh: update unzip using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for unzip uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh unzip
bash ./.scripts/uninstall.sh unzip
bash unzip/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./unzip/install.windows.ps1
pwsh ./unzip/uninstall.windows.ps1
```


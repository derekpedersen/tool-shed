# wget

wget is a command-line utility for downloading files from the web using HTTP, HTTPS, and FTP. Official site: https://www.gnu.org/software/wget/

## What it is used for

- Downloading files from remote endpoints
- Fetching artifacts and distributions for local setup
- Supporting scriptable network automation and CI tasks
- Working with CLI-based file retrieval in developer workflows

## Files

- update.sh: update wget using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for wget uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh wget
bash ./.scripts/uninstall.sh wget
bash wget/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./wget/install.windows.ps1
pwsh ./wget/uninstall.windows.ps1
```


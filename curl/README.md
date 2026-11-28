# curl

curl is a command-line tool for transferring data from or to a server using URLs. Official site: https://curl.se/

## What it is used for

- Fetching APIs and endpoints from the command line
- Testing HTTP services during development
- Downloading files and validating response payloads
- Working with REST and network troubleshooting tasks

## Files

- update.sh: update curl using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for curl uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh curl
bash ./.scripts/uninstall.sh curl
bash ./.scripts/update.sh curl
```

Standalone update:

```bash
bash curl/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./curl/install.windows.ps1
pwsh ./curl/uninstall.windows.ps1
```


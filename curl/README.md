# curl

curl is a command-line tool for transferring data from or to a server using URLs. Official site: https://curl.se/

## What it is used for

- Fetching APIs and endpoints from the command line
- Testing HTTP services during development
- Downloading files and validating response payloads
- Working with REST and network troubleshooting tasks

## Files

- install.sh: install curl directly for the curl module
- uninstall.sh: uninstall curl directly for the curl module
- update.sh: update curl using the standalone module updater
- install.ps1: PowerShell wrapper for curl installation on Windows
- uninstall.ps1: PowerShell wrapper for curl uninstallation on Windows
- update.ps1: PowerShell wrapper for curl updates on Windows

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
pwsh ./curl/install.ps1
pwsh ./curl/uninstall.ps1
```

## Notes

- On macOS, if `curl` is already available in `PATH`, install treats curl as already installed and does not force a Homebrew reinstall.


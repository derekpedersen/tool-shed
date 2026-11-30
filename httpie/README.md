# HTTPie

HTTPie is a user-friendly command-line HTTP client for testing APIs and interacting with web services from the shell. Official site: https://httpie.io/

## What it is used for

- Making HTTP requests to local and remote APIs
- Testing REST endpoints during development and debugging
- Working with JSON-based API interactions from the terminal
- Simplifying manual API verification in local workflows

## Files

- install.sh: install HTTPie directly for the HTTPie module
- uninstall.sh: uninstall HTTPie directly for the HTTPie module
- update.sh: update HTTPie using the standalone module updater
- install.ps1: install HTTPie through the Windows root entrypoint
- uninstall.ps1: uninstall HTTPie through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh httpie
bash ./.scripts/uninstall.sh httpie
bash httpie/update.sh
```

On Windows PowerShell:

```powershell
.\httpie\install.ps1
.\httpie\uninstall.ps1
```
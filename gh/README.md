# GitHub CLI

The GitHub CLI (`gh`) lets you work with GitHub repositories, pull requests, issues, and workflows directly from the terminal. Official site: https://cli.github.com/

## What it is used for

- Creating and reviewing pull requests from the shell
- Managing issues, releases, and repository metadata
- Working with GitHub Actions and CI from local workflows
- Supporting terminal-first GitHub productivity and automation

## Files

- install.sh: install GitHub CLI directly for the gh module
- uninstall.sh: uninstall GitHub CLI directly for the gh module
- update.sh: update GitHub CLI using the standalone module updater
- install.ps1: install GitHub CLI through the Windows root entrypoint
- uninstall.ps1: uninstall GitHub CLI through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh gh
bash ./.scripts/uninstall.sh gh
bash gh/update.sh
```

On Windows PowerShell:

```powershell
.\gh\install.ps1
.\gh\uninstall.ps1
```
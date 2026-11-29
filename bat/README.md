# bat

bat is a syntax-highlighted, Git-aware replacement for the shell `cat` command. Official site: https://github.com/sharkdp/bat

## What it is used for

- Viewing files with syntax highlighting in the terminal
- Inspecting code and config files more clearly than plain `cat`
- Working with Git-aware file previews in local development
- Improving shell productivity for read-heavy workflows

## Files

- install.sh: install bat directly for the bat module
- uninstall.sh: uninstall bat directly for the bat module
- update.sh: update bat using the standalone module updater
- install.ps1: install bat through the Windows root entrypoint
- uninstall.ps1: uninstall bat through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh bat
bash ./.scripts/uninstall.sh bat
bash ./.scripts/update.sh bat
```

Or, using the standalone updater:

```bash
bash bat/update.sh
```

On Windows PowerShell:

```powershell
.\bat\install.ps1
.\bat\uninstall.ps1
```
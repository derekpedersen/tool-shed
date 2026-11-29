# fd

fd is a fast and friendly alternative to `find` for quick file and directory searching. Official site: https://github.com/sharkdp/fd

## What it is used for

- Searching files and directories quickly from the shell
- Finding project files without verbose `find` syntax
- Simplifying codebase navigation in local development
- Speeding up file-oriented shell workflows

## Files

- install.sh: install fd directly for the fd module
- uninstall.sh: uninstall fd directly for the fd module
- update.sh: update fd using the standalone module updater
- install.ps1: install fd through the Windows root entrypoint
- uninstall.ps1: uninstall fd through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh fd
bash ./.scripts/uninstall.sh fd
bash ./.scripts/update.sh fd
```

Or, using the standalone script:

```bash
bash fd/update.sh
```

On Windows PowerShell:

```powershell
.\fd\install.ps1
.\fd\uninstall.ps1
```
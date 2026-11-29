# fzf

fzf is a fuzzy finder for the terminal that makes searching and selecting files or command output fast and interactive. Official site: https://github.com/junegunn/fzf

## What it is used for

- Fuzzy finding files, commands, and project content interactively
- Improving shell workflows for file selection and filtering
- Making search-driven terminal tasks much faster
- Supporting quick local navigation and command discovery

## Files

- update.sh: update fzf using the standalone module updater
- install.ps1: install fzf through the Windows root entrypoint
- uninstall.ps1: uninstall fzf through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh fzf
bash ./.scripts/uninstall.sh fzf
bash ./.scripts/update.sh fzf
bash fzf/update.sh
```

On Windows PowerShell:

```powershell
.\fzf\install.ps1
.\fzf\uninstall.ps1
```
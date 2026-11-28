# Git

Git is the standard version control system for tracking code changes, collaborating on repositories, and managing project history. Official site: https://git-scm.com/

## What it is used for

- Tracking source changes across repositories and branches
- Collaborating with teams on shared codebases
- Managing commit history, tags, and code review workflows
- Supporting local and remote development workflows across projects

## Files

- bash.sh: shell helpers for Git workflows
- install.sh: install Git directly for the Git module
- uninstall.sh: uninstall Git directly for the Git module
- update.sh: update Git using the standalone module updater
- install.windows.ps1: PowerShell wrapper for Git installation on Windows
- uninstall.windows.ps1: Windows PowerShell wrapper for Git uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh git
bash ./.scripts/uninstall.sh git
bash git/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./git/install.windows.ps1
pwsh ./git/uninstall.windows.ps1
```


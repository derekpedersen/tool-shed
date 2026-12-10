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
- install.ps1: PowerShell wrapper for Git installation on Windows
- uninstall.ps1: Windows PowerShell wrapper for Git uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh git
bash ./.scripts/uninstall.sh git
bash git/update.sh
```

Standalone scripts can also be piped to Bash:

```bash
curl -fsSL https://raw.githubusercontent.com/derekpedersen/tool-shed/main/git/install.sh | bash -s -- --dry-run
curl -fsSL https://raw.githubusercontent.com/derekpedersen/tool-shed/main/git/uninstall.sh | bash -s -- --dry-run
curl -fsSL https://raw.githubusercontent.com/derekpedersen/tool-shed/main/git/update.sh | bash -s -- --dry-run
```

Review remote scripts before piping them to Bash. These wrappers download a temporary repository archive and rerun the matching standalone module; `--dry-run` previews the operation without installing, updating, or uninstalling.

PowerShell (Windows):

```powershell
pwsh ./git/install.ps1
pwsh ./git/uninstall.ps1
```


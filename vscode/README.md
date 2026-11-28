# Visual Studio Code

Visual Studio Code is a lightweight but powerful code editor used for development across many languages and workflows. Official site: https://code.visualstudio.com/

## What it is used for

- Editing code and configuration files locally
- Working across multiple languages and repos
- Supporting extensions, debugging, and local tooling
- Providing a consistent developer workstation editor for shell-driven workflows

## Files

- update.sh: update Visual Studio Code using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for Visual Studio Code uninstallation

## Aliases

Accepted alias names: code

## Usage

From repo root:

```bash
bash ./.scripts/install.sh vscode
bash ./.scripts/uninstall.sh vscode
bash vscode/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./vscode/install.windows.ps1
pwsh ./vscode/uninstall.windows.ps1
```


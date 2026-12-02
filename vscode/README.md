# Visual Studio Code

Visual Studio Code is a lightweight but powerful code editor used for development across many languages and workflows. Official site: https://code.visualstudio.com/

## What it is used for

- Editing code and configuration files locally
- Working across multiple languages and repos
- Supporting extensions, debugging, and local tooling
- Providing a consistent developer workstation editor for shell-driven workflows

## Files

- install.sh: install Visual Studio Code directly for the vscode module
- uninstall.sh: uninstall Visual Studio Code directly for the vscode module
- update.sh: update Visual Studio Code using the standalone module updater
- install.ps1: PowerShell wrapper for Visual Studio Code installation on Windows
- uninstall.ps1: PowerShell wrapper for Visual Studio Code uninstallation on Windows
- update.ps1: PowerShell wrapper for Visual Studio Code updates on Windows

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
pwsh ./vscode/install.ps1
pwsh ./vscode/uninstall.ps1
```

## Notes

- On macOS, if `/Applications/Visual Studio Code.app` already exists, install treats vscode as already installed.
- Homebrew cask remains the preferred manager on macOS when the app is not already present.


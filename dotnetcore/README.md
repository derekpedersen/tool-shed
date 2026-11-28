# .NET SDK

The .NET SDK is a cross-platform development toolkit for building and running .NET applications. Official site: https://dotnet.microsoft.com/

## What it is used for

- Building .NET and C# applications locally
- Running SDK tools for app development and testing
- Supporting backend, API, and cloud-native workloads
- Providing the standard platform for .NET-based projects

## Files

- install.sh: install the .NET SDK directly for the dotnetcore module
- uninstall.sh: uninstall the .NET SDK directly for the dotnetcore module
- install.windows.ps1: PowerShell wrapper for .NET SDK installation on Windows
- update.sh: update .NET through the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for .NET uninstallation

## Aliases

Accepted alias names: dotnet

## Usage

From repo root:

```bash
bash ./.scripts/install.sh dotnetcore
bash ./.scripts/uninstall.sh dotnetcore
bash ./.scripts/update.sh dotnetcore
```

PowerShell (Windows):

```powershell
pwsh ./dotnetcore/install.windows.ps1
pwsh ./dotnetcore/uninstall.windows.ps1
```

Standalone update:

```bash
bash dotnetcore/update.sh
```


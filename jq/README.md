# jq

jq is a lightweight command-line JSON processor for filtering, formatting, and inspecting JSON data from the shell. Official site: https://jqlang.github.io/jq/

## What it is used for

- Parsing and filtering JSON payloads in scripts
- Inspecting API responses and structured data quickly
- Building shell-based automation around JSON inputs and outputs
- Simplifying ad hoc data inspection during debugging

## Files

- update.sh: update jq using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for jq uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh jq
bash ./.scripts/uninstall.sh jq
bash jq/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./jq/install.windows.ps1
pwsh ./jq/uninstall.windows.ps1
```


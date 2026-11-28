# PostgreSQL

PostgreSQL is a powerful open-source relational database commonly used for application data, local development, and production workloads. Official site: https://www.postgresql.org/

## What it is used for

- Hosting application databases for local development
- Supporting data-backed services and schema work
- Running relational database workloads in dev and test setups
- Providing a reliable SQL engine for app and analytics use cases

## Files

- install.sh: install PostgreSQL directly for the PostgreSQL module
- uninstall.sh: uninstall PostgreSQL directly for the PostgreSQL module
- install.windows.ps1: PowerShell wrapper for PostgreSQL installation on Windows
- update.sh: update PostgreSQL using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for PostgreSQL uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh postgres
bash ./.scripts/uninstall.sh postgres
bash postgres/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./postgres/install.windows.ps1
pwsh ./postgres/uninstall.windows.ps1
```


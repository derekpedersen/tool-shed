# MySQL

MySQL is a widely used relational database engine for application data, local development, and data-backed services. Official site: https://www.mysql.com/

## What it is used for

- Running a local relational database for application development
- Supporting SQL-backed app workflows and testing
- Managing persistent data for dev and demo environments
- Providing a common database platform for app integration work

## Files

- update.sh: update MySQL tooling using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for MySQL tooling uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh mysql
bash ./.scripts/uninstall.sh mysql
bash mysql/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./mysql/install.windows.ps1
pwsh ./mysql/uninstall.windows.ps1
```


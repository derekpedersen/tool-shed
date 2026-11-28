# ClickHouse

ClickHouse is a columnar database for analytical queries, metrics, and event-driven observability workloads. Official site: https://clickhouse.com/

## What it is used for

- Running analytics-focused local databases
- Supporting metrics, search, and observability datasets
- Handling large read-heavy analytical workloads efficiently
- Providing a dev-friendly database for dashboards and data experiments

## Files

- install.sh: install ClickHouse directly for the ClickHouse module
- uninstall.sh: uninstall ClickHouse directly for the ClickHouse module
- install.windows.ps1: PowerShell wrapper for ClickHouse installation on Windows
- update.sh: update ClickHouse using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for ClickHouse uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh clickhouse
bash ./.scripts/uninstall.sh clickhouse
bash ./.scripts/update.sh clickhouse
bash clickhouse/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./clickhouse/install.windows.ps1
pwsh ./clickhouse/uninstall.windows.ps1
```


# Redis

Redis is an in-memory data store used for caching, sessions, queues, and fast read-heavy workloads. Official site: https://redis.io/

## What it is used for

- Caching frequently accessed data in local and production apps
- Supporting session storage and lightweight queue patterns
- Speeding up app performance for read-heavy workloads
- Running local dev stacks with cache and message patterns

## Files

- install.sh: install Redis directly for the Redis module
- uninstall.sh: uninstall Redis directly for the Redis module
- install.windows.ps1: PowerShell wrapper for Redis installation on Windows
- update.sh: update Redis using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for Redis uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh redis
bash ./.scripts/uninstall.sh redis
bash redis/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./redis/install.windows.ps1
pwsh ./redis/uninstall.windows.ps1
```


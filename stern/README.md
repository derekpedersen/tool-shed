# stern

stern tails logs from multiple Kubernetes pods and containers at the same time, making cluster debugging much easier. Official site: https://github.com/stern/stern

## What it is used for

- Watching logs across multiple pods at once
- Debugging application and service behavior in Kubernetes
- Filtering logs by container or workload during troubleshooting
- Supporting local cluster development and operational review

## Files

- update.sh: update stern using the standalone module updater
- install.ps1: install stern through the Windows root entrypoint
- uninstall.ps1: uninstall stern through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh stern
bash ./.scripts/uninstall.sh stern
bash stern/update.sh
```

On Windows PowerShell:

```powershell
.\stern\install.ps1
.\stern\uninstall.ps1
```
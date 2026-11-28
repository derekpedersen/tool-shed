# Elasticsearch

Elasticsearch is a distributed search and analytics engine commonly used for logs, search, and observability data. Official site: https://www.elastic.co/elasticsearch/

## What it is used for

- Indexing and searching large datasets and logs
- Supporting observability and analytics workflows
- Enabling search-focused app features and log analysis
- Running local search infrastructure for dev and testing

## Files

- install.sh: install Elasticsearch directly for the Elasticsearch module
- uninstall.sh: uninstall Elasticsearch directly for the Elasticsearch module
- install.windows.ps1: PowerShell wrapper for Elasticsearch installation on Windows
- update.sh: update Elasticsearch using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for Elasticsearch uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh elasticsearch
bash ./.scripts/uninstall.sh elasticsearch
bash ./.scripts/update.sh elasticsearch
```

PowerShell (Windows):

```powershell
pwsh ./elasticsearch/install.windows.ps1
pwsh ./elasticsearch/uninstall.windows.ps1
```

Standalone update:

```bash
bash elasticsearch/update.sh
```


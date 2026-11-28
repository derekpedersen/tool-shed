# Kafka

Apache Kafka is a distributed event streaming platform used for topics, event pipelines, and real-time data processing. Official site: https://kafka.apache.org/

## What it is used for

- Streaming events between services and systems
- Supporting real-time data pipelines and integrations
- Handling high-throughput message processing in distributed apps
- Running local event-streaming infrastructure for dev workloads

## Files

- update.sh: update Kafka tooling using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for Kafka tooling uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh kafka
bash ./.scripts/uninstall.sh kafka
bash kafka/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./kafka/install.windows.ps1
pwsh ./kafka/uninstall.windows.ps1
```


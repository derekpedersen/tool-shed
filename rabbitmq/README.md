# RabbitMQ

RabbitMQ is a message broker for decoupling application components and distributing asynchronous workloads. Official site: https://www.rabbitmq.com/

## What it is used for

- Handling message queues between application services
- Supporting asynchronous job and event-driven workflows
- Decoupling producers and consumers in distributed systems
- Running local messaging infrastructure for apps and demos

## Files

- update.sh: update RabbitMQ using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for RabbitMQ uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh rabbitmq
bash ./.scripts/uninstall.sh rabbitmq
bash rabbitmq/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./rabbitmq/install.windows.ps1
pwsh ./rabbitmq/uninstall.windows.ps1
```


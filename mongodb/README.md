# MongoDB

MongoDB is a document-oriented NoSQL database for flexible JSON-like data models and application workloads. Official site: https://www.mongodb.com/

## What it is used for

- Running document-based local app data stores
- Supporting JSON-centric application development and testing
- Working with event-driven and flexible-schema workloads
- Providing a local database for app demos and service stacks

## Files

- update.sh: update MongoDB tooling using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for MongoDB tooling uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh mongodb
bash ./.scripts/uninstall.sh mongodb
bash mongodb/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./mongodb/install.windows.ps1
pwsh ./mongodb/uninstall.windows.ps1
```


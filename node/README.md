# Node.js

Node.js is a JavaScript runtime for building web apps, developer tooling, serverless functions, and frontend build pipelines. Official site: https://nodejs.org/

## What it is used for

- Running JavaScript and TypeScript server-side applications
- Building web frontends and local toolchains with npm
- Supporting automation, scripts, and CLI utilities
- Working with modern JavaScript ecosystems and package management

## Files

- install.sh: install Node.js directly for the Node.js module
- uninstall.sh: uninstall Node.js directly for the Node.js module
- install.windows.ps1: PowerShell wrapper for Node.js installation on Windows
- update.sh: update Node.js using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for Node.js uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh node
bash ./.scripts/uninstall.sh node
bash node/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./node/install.windows.ps1
pwsh ./node/uninstall.windows.ps1
```


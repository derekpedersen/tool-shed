# SSH Keys

SSH keys provide a secure way to authenticate to remote hosts without entering a password repeatedly. Official docs: https://www.ssh.com/academy/ssh/keygen

## What it is used for

- Generating SSH keypairs for remote Linux and server access
- Enabling secure, passwordless authentication for dev workflows
- Working with GitHub, servers, and cloud hosts
- Providing a common local developer identity for remote access

## Files

- update.sh: update SSH key tools using the standalone module updater
- uninstall.windows.ps1: Windows PowerShell wrapper for SSH key tool uninstallation

## Usage

From repo root:

```bash
bash ./.scripts/install.sh ssh-key
bash ./.scripts/uninstall.sh ssh-key
bash ssh-key/update.sh
```

PowerShell (Windows):

```powershell
pwsh ./ssh-key/install.windows.ps1
pwsh ./ssh-key/uninstall.windows.ps1
```


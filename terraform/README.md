# Terraform

Terraform is an infrastructure-as-code tool for provisioning and managing cloud resources with declarative configuration. Official site: https://developer.hashicorp.com/terraform

## What it is used for

- Defining infrastructure as code for cloud environments
- Provisioning shared resources across dev, test, and production
- Supporting repeatable infrastructure automation in CI/CD
- Managing local and cloud-based platform setup consistently

## Files

- install.sh: install Terraform directly for the Terraform module
- uninstall.sh: uninstall Terraform directly for the Terraform module
- update.sh: update Terraform using the standalone module updater
- install.ps1: PowerShell wrapper for Terraform installation on Windows
- uninstall.ps1: PowerShell wrapper for Terraform uninstallation on Windows
- update.ps1: PowerShell wrapper for Terraform updates on Windows

## Usage

From repo root:

```bash
bash ./.scripts/install.sh terraform
bash ./.scripts/uninstall.sh terraform
bash terraform/update.sh
```

On Windows PowerShell:

```powershell
.\terraform\install.ps1
.\terraform\uninstall.ps1
```

## Notes

- On macOS, install attempts Homebrew first.
- If Homebrew install fails, install falls back to a direct Terraform binary install with SHA256 verification.
- Direct fallback requires `curl`, `jq`, and `unzip`, and may require non-interactive `sudo` to write `/usr/local/bin/terraform`.
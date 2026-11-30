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
- install.ps1: install Terraform through the Windows root entrypoint
- uninstall.ps1: uninstall Terraform through the Windows root entrypoint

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
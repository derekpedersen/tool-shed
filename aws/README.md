# AWS CLI

The AWS CLI lets you manage Amazon Web Services from the shell for deployment, automation, and infrastructure operations. Official site: https://aws.amazon.com/cli/

## What it is used for

- Managing AWS accounts, IAM, and cloud resources
- Deploying infrastructure and application stacks from scripts
- Automating dev and ops tasks in CI/CD environments
- Working with S3, EC2, EKS, and other AWS services from the terminal

## Files

- bash.sh: shell helpers for AWS workflows
- install.sh: install AWS CLI directly for the AWS module
- uninstall.sh: uninstall AWS CLI directly for the AWS module
- update.sh: update AWS CLI using the standalone module updater
- install.windows.ps1: PowerShell wrapper for AWS CLI installation on Windows
- uninstall.windows.ps1: Windows PowerShell wrapper for AWS CLI uninstallation

## Aliases

Accepted alias names: awscli

## Usage

From repo root:

```bash
bash ./.scripts/install.sh aws
bash ./.scripts/uninstall.sh aws
bash ./.scripts/update.sh aws
```

PowerShell (Windows):

```powershell
pwsh ./aws/install.windows.ps1
pwsh ./aws/uninstall.windows.ps1
```

Standalone update:

```bash
bash aws/update.sh
```


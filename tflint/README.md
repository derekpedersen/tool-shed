# TFLint

TFLint is a Terraform linter for catching configuration issues earlier in the workflow. Official site: https://github.com/terraform-linters/tflint

## What it is used for

- Validating Terraform configuration and module quality
- Catching unsafe or non-standard infrastructure patterns early
- Supporting safer infrastructure-as-code workflows in CI and local use
- Improving Terraform reliability before deployment

## Files

- update.sh: update TFLint using the standalone module updater
- install.ps1: install TFLint through the Windows root entrypoint
- uninstall.ps1: uninstall TFLint through the Windows root entrypoint

## Usage

From repo root:

```bash
bash ./.scripts/install.sh tflint
bash ./.scripts/uninstall.sh tflint
bash tflint/update.sh
```

On Windows PowerShell:

```powershell
.\tflint\install.ps1
.\tflint\uninstall.ps1
```
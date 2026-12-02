# TFLint

TFLint is a Terraform linter for catching configuration issues earlier in the workflow. Official site: https://github.com/terraform-linters/tflint

## What it is used for

- Validating Terraform configuration and module quality
- Catching unsafe or non-standard infrastructure patterns early
- Supporting safer infrastructure-as-code workflows in CI and local use
- Improving Terraform reliability before deployment

## Files

- install.sh: install TFLint directly for the tflint module
- uninstall.sh: uninstall TFLint directly for the tflint module
- update.sh: update TFLint using the standalone module updater
- install.ps1: PowerShell wrapper for TFLint installation on Windows
- uninstall.ps1: PowerShell wrapper for TFLint uninstallation on Windows
- update.ps1: PowerShell wrapper for TFLint updates on Windows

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

## Notes

- On macOS, install attempts Homebrew first.
- If Homebrew install fails, install falls back to a direct TFLint binary install with SHA256 verification.
- Direct fallback requires `curl`, `jq`, and `unzip`, and may require non-interactive `sudo` to write `/usr/local/bin/tflint`.
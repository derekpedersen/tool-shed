# Trivy

Trivy is a security scanner for vulnerabilities and configuration issues in files, containers, and infrastructure-as-code. Official site: https://trivy.dev/

## What it is used for

- Scanning container images and local files for vulnerabilities
- Reviewing IaC and config issues before deployment
- Supporting security checks in local tooling and CI pipelines
- Improving operational confidence in app and infra hygiene

## Files

- update.sh: update Trivy using the standalone module updater

## Usage

From repo root:

```bash
bash ./.scripts/install.sh trivy
bash ./.scripts/uninstall.sh trivy
bash trivy/update.sh
```
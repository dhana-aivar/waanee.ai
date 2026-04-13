# Wanee.ai deployment

Infrastructure and security tooling for Wanee on AWS (Terraform: VPC, EKS, LiveKit; CloudFormation for remote state bootstrap). See **[DEPLOYMENT.md](DEPLOYMENT.md)** for what gets provisioned and how to apply it.

## Mandatory first step after clone

```bash
./security/setup.sh
```

That script installs **pre-commit** and **detect-secrets**, wires **`.githooks/`** as `core.hooksPath`, and appends **local-only** patterns to **`.git/info/exclude`** so Terraform caches (for example `**/.terraform/`) and sensitive `*.auto.tfvars` files are not committed. There is **no committed `.gitignore`** in this repository; run the setup script (or maintain your own global excludes) so `git add .` stays safe.

## Security scanning

- **Pre-commit**: configured in [`.pre-commit-config.yaml`](.pre-commit-config.yaml); baseline at [`security/.secrets.baseline`](security/.secrets.baseline).
- **CI**: [`.github/workflows/security-scan.yml`](.github/workflows/security-scan.yml).
- More detail: [`security/secret-scan-readme.md`](security/secret-scan-readme.md), [`SECURITY-PIPELINE.md`](SECURITY-PIPELINE.md).

## Support

For infrastructure or access issues, contact the DevOps team.

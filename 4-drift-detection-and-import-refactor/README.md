# Drift Detection & Import Refactor (offline-first)

Hands-on lab for Terraform drift detection, `terraform import`, the `moved {}`
block, and state surgery — built entirely on the `random` + `local` providers so
the core flows run **offline, with no cloud credentials and no billable
resource**.

## Layout

| Path | Role |
| --- | --- |
| `versions.tf` / `variables.tf` / `main.tf` / `outputs.tf` | Offline baseline: a `random_pet` (stateful identifier) + a `local_file` (drift target). |
| `import-block.tf.example` | Declarative `import {}` block (Terraform 1.5+) importing a `terraform_data`. Rename to `.tf` to use. |
| `moved-block.tf.example` | Safe refactor `moved {}` block (Terraform 1.1+). Rename to `.tf` to use. |
| `terragrunt.hcl` + `live/dev/terragrunt.hcl` | Terragrunt DRY config with a **local** backend (offline). |
| `policy/terraform.rego` | OPA/conftest policy: block destroys, block recreates, block cloud providers. |
| `.pipeline/.github/workflows/drift-detect.yaml` | Scheduled `plan` (never `apply`) that alerts on drift. |
| `scripts/cleanup.sh` / `scripts/verify-zero-cost.sh` | Tear-down + orphan sweep + clean-tree proof. |
| `backend.tf.cloud` | OPTIONAL S3 remote backend with native `use_lockfile` (require-creds). |

## Quick start (offline)

```bash
terraform init
terraform apply -auto-approve
# create drift by editing the managed file out-of-band:
echo "port=9090" >> generated/app.conf
terraform plan -detailed-exitcode    # exit code 2 = drift detected
```

## Offline policy / security scans

```bash
terraform plan -out=tfplan.binary
terraform show -json tfplan.binary > tfplan.json
conftest test --policy policy tfplan.json   # OPA gate
tfsec .                                      # security scan of the .tf
checkov -d .                                 # security scan of the .tf
```

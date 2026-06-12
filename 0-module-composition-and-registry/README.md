# 0 — Module Composition and Terraform Registry (offline-first)

A 100% offline Terraform lab for module composition and the public Registry. No
cloud account, no credentials, no spend. Everything here runs with the
`hashicorp/random`, `hashicorp/local` and `hashicorp/null` providers plus one
pure-null public Registry module (`cloudposse/label/null`).

## What it demonstrates

- **Registry composition + version pin** — `module "label"` consumes
  `cloudposse/label/null` with `version = "~> 0.25"`. `terraform init` resolves
  it over HTTPS (no cloud auth) and records it in `.terraform/modules/modules.json`.
- **Local child module + input/output contract** — `modules/labeled-file` has a
  `variable` with a `validation` block and two `output`s; the root wires the
  label module's output into the child module's input (output -> input chaining).
- **Module resource addressing + `moved {}`** — renaming `module.artifact` to
  `module.file` changes every address (`module.artifact.*` -> `module.file.*`),
  which Terraform reads as destroy+recreate; a `moved {}` block collapses it to a
  no-op state move.

## Run it (no credentials)

```bash
terraform fmt -check -diff
terraform init           # resolves the public label module + 3 providers
terraform validate
terraform plan -out=tfplan.binary
terraform apply tfplan.binary   # writes ./out/<artifact>.json, no cloud
terraform destroy -auto-approve
```

## Policy + Terragrunt (offline)

```bash
# OPA/conftest: fail any registry module missing a version pin
terraform show -json tfplan.binary > plan.json
conftest test plan.json --policy policy

# tfsec: scan the .tf for misconfig (offline)
tfsec .

# terragrunt: same root module, local backend (no S3/DynamoDB)
terragrunt init
terragrunt plan
```

To graduate to a real remote backend, swap `backend = "local"` for `"s3"` in
`terragrunt.hcl` and supply bucket/region/dynamodb — that step alone is
require-creds; everything above is offline.

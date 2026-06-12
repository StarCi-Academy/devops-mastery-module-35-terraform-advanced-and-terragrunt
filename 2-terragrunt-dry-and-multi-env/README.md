# 2-terragrunt-dry-and-multi-env — offline lab

DRY Terragrunt over a shared module set, multi-env via folder structure, `run-all`
orchestration with `dependency` + `mock_outputs`, and policy-as-code scans — all
runnable **100% offline** with the `local` and `random` providers and `backend "local"`.

## Layout

```
modules/
  network/main.tf   # random_id -> synthetic vpc_id + subnet ids (outputs)
  app/main.tf       # random_string + local_file; consumes network outputs
live/
  terragrunt.hcl    # root: backend local + generate provider, DRY once
  dev/network|app/  # thin children: include root + source + inputs
  prod/network|app/ # same shared modules, only inputs + state path differ
policy/
  terragrunt.rego   # conftest: deny "vpc-mock-" in applied plan (mock leak guard)
  scan-target.tf    # static target for checkov + tfsec (never applied)
```

## Run (offline)

```bash
cd live/dev/network && terragrunt apply -auto-approve   # generate block writes backend.tf/provider.tf
cd ../app && terragrunt plan                            # mock_outputs let plan run before network
cd .. && terragrunt run-all apply --non-interactive     # network before app, topological order
```

## Policy-as-code (offline, no apply)

```bash
checkov -f policy/scan-target.tf        # CKV findings on the mis-configured bucket
tfsec policy/                           # tfsec findings on the same HCL
terraform -chdir=live/dev/app show -json tfplan.json | conftest test -p policy -   # rego mock-leak guard
```

## Cloud extension (optional, require-creds)

Swap the root `remote_state` backend from `local` to `s3` and provide AWS credentials to
store state in a versioned bucket with DynamoDB locking. Not required for any lab flow.

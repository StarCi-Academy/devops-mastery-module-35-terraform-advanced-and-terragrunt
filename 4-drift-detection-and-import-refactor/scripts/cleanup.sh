#!/usr/bin/env bash
# cleanup.sh — tear down the lab. The offline tier leaves only files on disk, but
# state surgery (state rm) can leave an ORPHAN that `terraform destroy` will not
# touch, so we explicitly sweep the generated/ + import-target/ directories too.
set -euo pipefail

echo "==> terraform destroy (managed resources)"
terraform destroy -auto-approve || true

echo "==> sweep orphans left by state rm (destroy cannot see un-tracked files)"
rm -rf generated/

echo "==> sweep terragrunt-generated state, if any"
rm -f live/dev/terraform.tfstate live/dev/terraform.tfstate.backup

echo "==> done. Run ./scripts/verify-zero-cost.sh to confirm a clean tree."

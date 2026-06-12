# terragrunt.hcl (root) — DRY config inherited by every child stack.
# This lab uses a LOCAL backend so it runs fully offline. In production you would
# point remote_state at an S3/GCS bucket; the keep-it-DRY pattern is identical.
remote_state {
  backend = "local"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    # One state file per stack, keyed by the child's path under the repo root.
    path = "${get_terragrunt_dir()}/terraform.tfstate"
  }
}

# The required_providers live in the shared module's versions.tf, so we do NOT
# generate a second providers block here (Terraform allows only one). Terragrunt
# still injects the local backend above, keeping the whole stack offline.

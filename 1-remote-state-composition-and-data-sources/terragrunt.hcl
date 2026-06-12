# terragrunt.hcl (ROOT) — DRY backend + provider generation for every layer.
# Terragrunt's job here is to (1) generate an identical `backend "local"` block
# per layer with a DISTINCT key, and (2) let `terragrunt run-all apply/destroy`
# walk the dependency graph in the RIGHT order (network before app on apply,
# reverse on destroy) — solving the destroy-order gotcha that raw Terraform
# leaves to the operator.
#
# Runs fully OFFLINE: backend = "local". The S3 + DynamoDB cloud variant is the
# require-creds branch documented in the lesson (§2.1.5 Flow 5) — swap the
# generated backend block to "s3" and Terragrunt fills the per-layer key.

# Per-layer local backend. find_in_parent_folders() + path_relative_to_include()
# give each layer its own state file path => state isolation per layer.
remote_state {
  backend = "local"
  generate = {
    path      = "backend.generated.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    path = "${path_relative_to_include()}/terraform.tfstate"
  }
}

# Shared provider versions for every layer (DRY — declared once).
generate "providers" {
  path      = "providers.generated.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = ">= 1.5"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}
EOF
}

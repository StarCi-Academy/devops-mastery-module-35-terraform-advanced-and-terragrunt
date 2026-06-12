# root terragrunt.hcl — DRY backend + provider defined ONCE for every child to inherit.
# OFFLINE-FIRST: backend "local" writes state to disk; no S3/cloud credentials required.

locals {
  # Single source of truth for cross-env settings; override per child via inputs.
  course = "devops-mastery"
}

# remote_state defines the backend ONCE. generate writes backend.tf into each module dir.
# path_relative_to_include() makes the state key follow the folder path automatically,
# so dev/network and prod/network can never collide on the same state file.
remote_state {
  backend = "local"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }
  config = {
    path = "${get_parent_terragrunt_dir()}/../state/${path_relative_to_include()}/terraform.tfstate"
  }
}

# generate "provider" writes provider.tf into each module dir. The local/random providers
# need no cloud auth, so every child applies fully offline.
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite"
  contents  = <<EOF
provider "random" {}
provider "local" {}
EOF
}

# Root inputs are merged into every child's inputs; child overrides what differs per env.
inputs = {
  course = local.course
}

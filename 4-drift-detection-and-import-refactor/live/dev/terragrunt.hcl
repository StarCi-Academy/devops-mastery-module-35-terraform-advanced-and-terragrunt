# live/dev/terragrunt.hcl — the dev environment stack.
# Inherits backend + providers from the root terragrunt.hcl via include, then
# points at the shared Terraform module in the repo root and passes inputs.
include "root" {
  path = find_in_parent_folders()
}

terraform {
  # Use the lab's root module as the source. In a real repo this would be a
  # versioned module ref (git::...//modules/app?ref=v1.2.0).
  source = "../.."
}

inputs = {
  lesson     = "4-drift-detection-and-import-refactor-dev"
  pet_length = 3
}

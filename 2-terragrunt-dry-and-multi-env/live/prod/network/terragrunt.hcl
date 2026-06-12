# prod/network — same shared module as dev, only inputs + auto state path differ.
include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "${get_parent_terragrunt_dir()}/../modules//network"
}

inputs = {
  environment = "prod"
  cidr        = "10.1.0.0/16"
}

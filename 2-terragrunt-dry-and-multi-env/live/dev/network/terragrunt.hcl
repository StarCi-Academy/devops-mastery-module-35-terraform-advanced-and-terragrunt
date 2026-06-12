# dev/network — thin child: inherit root, point at shared module, override inputs per env.
include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "${get_parent_terragrunt_dir()}/../modules//network"
}

inputs = {
  environment = "dev"
  cidr        = "10.0.0.0/16"
}

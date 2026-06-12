# prod/app — same shared module + dependency wiring as dev/app; only env inputs differ.
include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "${get_parent_terragrunt_dir()}/../modules//app"
}

dependency "network" {
  config_path = "../network"

  mock_outputs = {
    vpc_id             = "vpc-mock-00000000"
    private_subnet_ids = ["subnet-mock-00000000", "subnet-mock-11111111"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  environment = "prod"
  vpc_id      = dependency.network.outputs.vpc_id
  subnet_id   = dependency.network.outputs.private_subnet_ids[0]
}

# dev/app — depends on dev/network; reads its outputs via a Terragrunt dependency block.
include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "${get_parent_terragrunt_dir()}/../modules//app"
}

# dependency wires app -> network: fetches real outputs AND enforces apply order in run-all.
dependency "network" {
  config_path = "../network"

  # mock_outputs let `plan`/`validate` run before network is applied (CI plan-all).
  # mock_outputs_allowed_terraform_commands restricts mocks to plan/validate so a mock
  # value can NEVER reach a real apply.
  mock_outputs = {
    vpc_id             = "vpc-mock-00000000"
    private_subnet_ids = ["subnet-mock-00000000", "subnet-mock-11111111"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  environment = "dev"
  vpc_id      = dependency.network.outputs.vpc_id
  subnet_id   = dependency.network.outputs.private_subnet_ids[0]
}

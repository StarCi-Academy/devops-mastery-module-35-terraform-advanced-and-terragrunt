# live/dev/terragrunt.hcl
# The dev environment. Inherits the LOCAL backend from the root config and
# points at the shared terraform/ module with compliant (policy-passing) inputs.

include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../terraform"
}

inputs = {
  acl                  = "private"
  encryption_algorithm = "aws:kms"
  cost_center          = "platform"
  environment          = "dev"
}

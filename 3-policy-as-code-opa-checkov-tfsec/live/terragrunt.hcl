# live/terragrunt.hcl
# Root Terragrunt config shared by every environment under live/.
# Generates a LOCAL backend block so the whole lab runs offline — no S3,
# no DynamoDB, no cloud credentials. Swap this generate block for an "s3"
# backend only in the optional require-creds path.

remote_state {
  backend = "local"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    path = "${get_terragrunt_dir()}/terraform.tfstate"
  }
}

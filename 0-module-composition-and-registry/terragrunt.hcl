# Terragrunt wraps this root module. The remote_state block below generates a
# backend.tf for us. We use the `local` backend so the lab is 100% offline — no
# S3/DynamoDB, no cloud credentials. Swap `backend = "local"` for `"s3"` (and
# fill the config) when you graduate to a real remote backend.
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

# Inputs passed down to the Terraform root module, equivalent to -var flags.
inputs = {
  lesson_slug = "module-composition"
  environment = "lab"
}

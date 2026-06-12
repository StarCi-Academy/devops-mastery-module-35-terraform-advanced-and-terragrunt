# versions.tf — pin Terraform core + offline providers.
# The whole hands-on tier runs with random + local providers only: NO cloud
# credentials, NO billable resource. import {} needs >= 1.5, moved {} needs >= 1.1.
terraform {
  required_version = ">= 1.5"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

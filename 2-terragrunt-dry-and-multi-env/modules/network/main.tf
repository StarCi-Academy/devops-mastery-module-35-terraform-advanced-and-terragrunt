terraform {
  required_version = ">= 1.6.0"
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

variable "environment" {
  description = "Environment name (dev/prod) — injected per-folder by Terragrunt inputs."
  type        = string
}

variable "cidr" {
  description = "Network CIDR for this environment — overridden per env via Terragrunt inputs."
  type        = string
}

# random_id stands in for a cloud-allocated VPC id so the lab runs 100% offline.
resource "random_id" "vpc" {
  byte_length = 4
  keepers = {
    cidr        = var.cidr
    environment = var.environment
  }
}

# Two subnet ids derived deterministically from the same keepers.
resource "random_id" "subnet" {
  count       = 2
  byte_length = 4
  keepers = {
    cidr        = var.cidr
    environment = var.environment
    index       = count.index
  }
}

output "vpc_id" {
  description = "Synthetic VPC id consumed by the app layer via a Terragrunt dependency block."
  value       = "vpc-${random_id.vpc.hex}"
}

output "private_subnet_ids" {
  description = "Synthetic private subnet ids consumed by the app layer."
  value       = [for s in random_id.subnet : "subnet-${s.hex}"]
}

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

variable "vpc_id" {
  description = "VPC id from the network layer, wired by a Terragrunt dependency block."
  type        = string
}

variable "subnet_id" {
  description = "Subnet id from the network layer, wired by a Terragrunt dependency block."
  type        = string
}

# random_string stands in for a cloud app instance id so the lab runs 100% offline.
resource "random_string" "app_id" {
  length  = 8
  special = false
  upper   = false
  keepers = {
    vpc_id      = var.vpc_id
    environment = var.environment
  }
}

# local_file is the observable artefact: a rendered "deployment manifest" written to disk.
# Its content embeds the wired-in vpc_id/subnet_id so a mock_outputs leak is visible on disk.
resource "local_file" "deployment" {
  filename = "${path.module}/deployment-${var.environment}.json"
  content = jsonencode({
    environment = var.environment
    app_id      = random_string.app_id.result
    vpc_id      = var.vpc_id
    subnet_id   = var.subnet_id
  })
}

output "app_id" {
  description = "Synthetic app instance id for this environment."
  value       = random_string.app_id.result
}

output "deployment_manifest_path" {
  description = "Path of the rendered deployment manifest written by the app layer."
  value       = local_file.deployment.filename
}

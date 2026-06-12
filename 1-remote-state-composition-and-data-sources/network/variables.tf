# variables.tf (network layer) — inputs with validation so a bad value fails
# fast at `plan`, BEFORE any state is touched.

variable "environment" {
  description = "Environment name (dev/staging/prod) — part of the fabric tag."
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "subnet_count" {
  description = "Number of private subnets the network layer exposes to upper layers."
  type        = number
  default     = 3
  validation {
    condition     = var.subnet_count >= 1 && var.subnet_count <= 6
    error_message = "subnet_count must be between 1 and 6."
  }
}

variable "cidr_prefix" {
  description = "First two octets of the simulated VPC CIDR (e.g. 10.0)."
  type        = string
  default     = "10.0"
}

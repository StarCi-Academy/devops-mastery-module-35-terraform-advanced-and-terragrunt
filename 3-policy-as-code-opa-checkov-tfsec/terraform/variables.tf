# terraform/variables.tf
# Inputs that the offline manifest carries. Defaults are intentionally
# "non-compliant" (public ACL, no encryption, no cost center) so the Rego
# policy denies the default plan; override them to make the policy pass.

variable "acl" {
  description = "ACL of the manifest. \"public-read\" is denied by the Rego policy."
  type        = string
  default     = "public-read"
}

variable "encryption_algorithm" {
  description = "Encryption algorithm. Empty string means encryption disabled (denied)."
  type        = string
  default     = ""
}

variable "cost_center" {
  description = "CostCenter tag. Empty string is denied by the tag-enforcement policy."
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment tag. Must be one of dev/staging/prod."
  type        = string
  default     = "dev"
}

variable "name_prefix" {
  type        = string
  description = "Prefix for the generated artifact name. Must start with 'lesson-' so cleanup tooling can match by convention."

  validation {
    condition     = can(regex("^lesson-", var.name_prefix))
    error_message = "name_prefix must start with 'lesson-' so the artifact is greppable for cleanup."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tag map merged into the artifact content. Lets the root module inject a common label set."
  default     = {}
}

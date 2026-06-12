# variables.tf (app layer) — inputs for the workload placed on top of the
# network fabric. instance_size is the value students flip in the blast-radius
# demo (§2.1.5 Flow 3) to prove the plan never touches the network layer.

variable "instance_size" {
  description = "Simulated app instance size — changing it must NOT touch the network layer."
  type        = string
  default     = "small"
  validation {
    condition     = contains(["small", "medium", "large"], var.instance_size)
    error_message = "instance_size must be one of: small, medium, large."
  }
}

variable "network_state_path" {
  description = "Filesystem path to the network layer state file (the remote_state source)."
  type        = string
  default     = "../network/network.tfstate"
}

# outputs.tf (network layer) — these outputs are the PUBLIC CONTRACT (an API)
# that upper layers depend on through terraform_remote_state. Renaming or
# removing an output is a BREAKING change for every consumer — treat it like a
# versioned API, not an implementation detail.

output "vpc_id" {
  description = "Simulated VPC id — primary handle consumed by the app layer."
  value       = "vpc-${random_id.vpc.hex}"
}

output "vpc_cidr" {
  description = "VPC CIDR block — consumers derive security-group rules from it."
  value       = "${var.cidr_prefix}.0.0/16"
}

output "private_subnet_ids" {
  description = "Ordered list of private subnet ids the app layer places workloads into."
  value       = [for s in random_id.subnet : "subnet-${s.hex}"]
}

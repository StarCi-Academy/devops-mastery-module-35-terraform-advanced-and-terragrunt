# outputs.tf (app layer) — surface what the workload resolved, so a test can
# assert the app was wired into the network layer's real subnet id.

output "instance_id" {
  description = "Simulated app instance id (owned by THIS layer's state)."
  value       = "i-${random_id.app.hex}"
}

output "placed_in_vpc" {
  description = "VPC id resolved cross-stack from the network layer — proves the wiring."
  value       = local.vpc_id
}

output "placed_in_subnet" {
  description = "Subnet id the workload was placed into (from network outputs)."
  value       = local.subnet_ids[0]
}

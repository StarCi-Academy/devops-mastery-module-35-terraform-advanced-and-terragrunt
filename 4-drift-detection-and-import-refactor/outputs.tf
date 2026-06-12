# outputs.tf — surface the generated identifiers for the lab scripts.
output "server_name" {
  description = "The random pet name stored in state; stable across applies."
  value       = random_pet.server.id
}

output "config_path" {
  description = "Path of the managed file; editing it out-of-band creates drift."
  value       = local_file.config.filename
}

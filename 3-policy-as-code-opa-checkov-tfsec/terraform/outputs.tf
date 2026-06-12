# terraform/outputs.tf
output "bucket_name" {
  description = "Generated manifest name (random_pet id)."
  value       = random_pet.bucket_name.id
}

output "manifest_path" {
  description = "On-disk path of the rendered manifest file."
  value       = local_file.bucket_manifest.filename
}

output "artifact_id" {
  value       = local.artifact_name
  description = "The unique artifact name (prefix + random suffix). The only handle a caller needs."
}

output "file_path" {
  value       = local_file.artifact.filename
  description = "On-disk path of the written artifact, for a downstream module or test to consume."
}

output "label_id" {
  value       = module.label.id
  description = "The composed label id from the public registry module (e.g. starci-lab-module-composition)."
}

output "artifact_id" {
  value       = module.artifact.artifact_id
  description = "Re-exported from the local child module, so a test/CI can read it via terraform output."
}

output "artifact_path" {
  value       = module.artifact.file_path
  description = "On-disk path of the file the local child module wrote."
}

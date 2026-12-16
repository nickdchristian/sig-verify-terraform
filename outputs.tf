output "resource_prefix" {
  description = "Computed resource prefix"
  value       = local.resource_prefix
}

output "metadata_id" {
  description = "Terraform data resource ID"
  value       = terraform_data.metadata.id
}

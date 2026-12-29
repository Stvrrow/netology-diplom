output "state_bucket" {
  description = "Бакет Terraform state"
  value       = yandex_storage_bucket.state.bucket
}

output "registry_id" {
  description = "ID Container Registry"
  value       = yandex_container_registry.app.id
}

output "access_key" {
  description = "Ключ S3"
  value       = yandex_iam_service_account_static_access_key.state.access_key
  sensitive   = true
}

output "secret_key" {
  description = "Секретный ключ S3"
  value       = yandex_iam_service_account_static_access_key.state.secret_key
  sensitive   = true
}

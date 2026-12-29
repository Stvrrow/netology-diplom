resource "yandex_container_registry" "app" {
  folder_id = var.folder_id
  name      = "${var.project_name}-app"
}

resource "yandex_storage_bucket" "state" {
  folder_id = var.folder_id
  bucket    = var.state_bucket_name
}

locals {
  terraform_roles = toset([
    "compute.editor",
    "vpc.admin",
    "storage.editor",
  ])
}

resource "yandex_resourcemanager_folder_iam_member" "terraform" {
  for_each = local.terraform_roles

  folder_id = var.folder_id
  role      = each.value
  member    = "serviceAccount:${var.terraform_service_account_id}"
}

resource "yandex_iam_service_account_iam_member" "terraform" {
  service_account_id = var.terraform_service_account_id
  role               = "iam.serviceAccounts.user"
  member             = "serviceAccount:${var.terraform_service_account_id}"
}

resource "yandex_container_registry_iam_binding" "terraform" {
  registry_id = yandex_container_registry.app.id
  role        = "container-registry.images.pusher"
  members     = ["serviceAccount:${var.terraform_service_account_id}"]
}

resource "yandex_iam_service_account_static_access_key" "state" {
  service_account_id = var.terraform_service_account_id
  description        = "S3 backend"
}

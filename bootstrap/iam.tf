resource "yandex_iam_service_account" "terraform" {
  folder_id = var.folder_id
  name      = "terra"
}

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
  member    = "serviceAccount:${yandex_iam_service_account.terraform.id}"
}

resource "yandex_iam_service_account_iam_member" "terraform" {
  service_account_id = yandex_iam_service_account.terraform.id
  role               = "iam.serviceAccounts.user"
  member             = "serviceAccount:${yandex_iam_service_account.terraform.id}"
}

resource "yandex_container_registry_iam_binding" "terraform" {
  registry_id = yandex_container_registry.app.id
  role        = "container-registry.images.pusher"
  members     = ["serviceAccount:${yandex_iam_service_account.terraform.id}"]
}

resource "yandex_iam_service_account_static_access_key" "state" {
  service_account_id = yandex_iam_service_account.terraform.id
  description        = "S3 backend"
}

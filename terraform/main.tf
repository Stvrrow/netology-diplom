module "vpc" {
  source = "./vpc"

  env_name  = var.project_name
  folder_id = var.folder_id
  subnets   = var.subnets
  private_subnets = toset([
    for node in var.nodes : node.subnet if node.role == "worker"
  ])
}

data "yandex_compute_image" "ubuntu" {
  family = var.image_family
}

resource "yandex_compute_instance" "nodes" {
  for_each = var.nodes

  name                      = "${var.project_name}-${each.key}"
  folder_id                 = var.folder_id
  platform_id               = var.platform_id
  zone                      = var.subnets[each.value.subnet].zone
  service_account_id        = var.terraform_service_account_id
  allow_stopping_for_update = true

  resources {
    cores         = var.vms_resources[each.value.role].cores
    memory        = var.vms_resources[each.value.role].memory
    core_fraction = var.vms_resources[each.value.role].core_fraction
  }

  boot_disk {
    initialize_params {
      name     = "${var.project_name}-${each.key}-disk"
      image_id = data.yandex_compute_image.ubuntu.id
      size     = var.vms_resources[each.value.role].disk_size
      type     = var.vms_resources[each.value.role].disk_type
    }
  }

  scheduling_policy {
    preemptible = each.value.role == "worker"
  }

  network_interface {
    subnet_id          = module.vpc.subnets[each.value.subnet].id
    nat                = each.value.role == "control"
    security_group_ids = [yandex_vpc_security_group.nodes.id]
  }

  metadata = {
    user-data = templatefile("${path.module}/cloud-init.yml.tftpl", {
      ssh_user       = var.ssh_user
      ssh_public_key = trimspace(local.ssh_public_key)
    })
  }

  labels = merge(local.labels, { role = each.value.role })
}

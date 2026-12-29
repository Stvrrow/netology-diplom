resource "yandex_vpc_security_group" "nodes" {
  name       = "${var.project_name}-cluster"
  folder_id  = var.folder_id
  network_id = module.vpc.network_id

  dynamic "ingress" {
    for_each = local.security_group_ingress

    content {
      protocol       = ingress.value.protocol
      description    = ingress.value.description
      v4_cidr_blocks = ingress.value.v4_cidr_blocks
      port           = ingress.value.port
    }
  }

  ingress {
    protocol          = "ANY"
    predefined_target = "self_security_group"
    description       = "Трафик между узлами"
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
    description    = "Исходящий трафик"
  }
}

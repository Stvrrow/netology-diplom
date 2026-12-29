resource "yandex_vpc_network" "this" {
  name      = var.env_name
  folder_id = var.folder_id
}

resource "yandex_vpc_subnet" "this" {
  for_each = var.subnets

  name           = "${var.env_name}-${each.key}"
  folder_id      = var.folder_id
  zone           = each.value.zone
  network_id     = yandex_vpc_network.this.id
  v4_cidr_blocks = [each.value.cidr]
  route_table_id = contains(var.private_subnets, each.key) ? yandex_vpc_route_table.private.id : null
}

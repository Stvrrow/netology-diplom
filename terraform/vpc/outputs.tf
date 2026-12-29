output "network_id" {
  description = "ID сети VPC"
  value       = yandex_vpc_network.this.id
}

output "subnets" {
  description = "Подсети VPC"
  value = {
    for name, subnet in yandex_vpc_subnet.this : name => {
      id   = subnet.id
      zone = subnet.zone
      cidr = one(subnet.v4_cidr_blocks)
    }
  }
}

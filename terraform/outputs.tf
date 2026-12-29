output "network_id" {
  description = "ID сети VPC"
  value       = module.vpc.network_id
}

output "subnets" {
  description = "Подсети VPC"
  value       = module.vpc.subnets
}

output "vms_info" {
  description = "Информация о ВМ"
  value = {
    for name, vm in yandex_compute_instance.nodes : name => {
      name        = vm.name
      role        = var.nodes[name].role
      zone        = vm.zone
      internal_ip = vm.network_interface[0].ip_address
      external_ip = var.nodes[name].role == "control" ? vm.network_interface[0].nat_ip_address : null
      fqdn        = vm.fqdn
    }
  }
}


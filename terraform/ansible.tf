resource "local_file" "hosts_template" {
  filename = "${path.module}/hosts.ini"
  content = templatefile("${path.module}/hosts.tftpl", {
    control              = { for name, vm in yandex_compute_instance.nodes : name => vm if var.nodes[name].role == "control" }
    workers              = { for name, vm in yandex_compute_instance.nodes : name => vm if var.nodes[name].role == "worker" }
    ssh_user             = var.ssh_user
    ssh_private_key_path = abspath(pathexpand(var.ssh_private_key_path))
    jump_host = one([
      for name, vm in yandex_compute_instance.nodes : vm.network_interface[0].nat_ip_address
      if var.nodes[name].role == "control"
    ])
  })
}

locals {
  ssh_public_key = file(pathexpand(var.ssh_public_key_path))

  labels = {
    project = var.project_name
    owner   = "a-strelnikov"
  }

  security_group_ingress = [
    {
      protocol       = "TCP"
      description    = "SSH"
      v4_cidr_blocks = ["0.0.0.0/0"]
      port           = 22
    },
    {
      protocol       = "TCP"
      description    = "Kubernetes API"
      v4_cidr_blocks = ["0.0.0.0/0"]
      port           = 6443
    },
    {
      protocol       = "TCP"
      description    = "HTTP"
      v4_cidr_blocks = ["0.0.0.0/0"]
      port           = 80
    },
  ]
}

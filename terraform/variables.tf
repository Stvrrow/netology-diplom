variable "cloud_id" {
  type        = string
  default     = "b1guohstegncqg2mha33"
  description = "ID облака"
}

variable "folder_id" {
  type        = string
  default     = "b1g97l54gs7uc520slok"
  description = "ID каталога"
}

variable "terraform_service_account_id" {
  type        = string
  default     = "ajeajnsgvtn9tq2mvu5k"
  description = "ID сервисного аккаунта"
}

variable "project_name" {
  type        = string
  default     = "netology"
  description = "Префикс имён ресурсов"
}

variable "default_zone" {
  type        = string
  default     = "ru-central1-a"
  description = "Зона по умолчанию"
}

variable "platform_id" {
  type        = string
  default     = "standard-v3"
  description = "Платформа ВМ"
}

variable "image_family" {
  type        = string
  default     = "ubuntu-2204-lts"
  description = "Семейство образа"
}

variable "ssh_public_key_path" {
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
  description = "Путь к открытому SSH-ключу"
}

variable "ssh_private_key_path" {
  type        = string
  default     = "~/.ssh/id_ed25519"
  description = "Путь к закрытому SSH-ключу"
}

variable "ssh_user" {
  type        = string
  default     = "ubuntu"
  description = "Пользователь SSH"
}

variable "subnets" {
  type = map(object({
    zone = string
    cidr = string
  }))
  default = {
    a = { zone = "ru-central1-a", cidr = "10.30.10.0/24" }
    d = { zone = "ru-central1-d", cidr = "10.30.20.0/24" }
    e = { zone = "ru-central1-e", cidr = "10.30.30.0/24" }
  }
  description = "Подсети VPC"
}

variable "nodes" {
  type = map(object({
    role   = string
    subnet = string
  }))
  default = {
    control  = { role = "control", subnet = "a" }
    worker-1 = { role = "worker", subnet = "d" }
    worker-2 = { role = "worker", subnet = "e" }
  }
  description = "Узлы Kubernetes"
}

variable "vms_resources" {
  type = map(object({
    cores         = number
    memory        = number
    core_fraction = number
    disk_size     = number
    disk_type     = string
  }))
  default = {
    control = {
      cores         = 2
      memory        = 4
      core_fraction = 20
      disk_size     = 10
      disk_type     = "network-ssd"
    }
    worker = {
      cores         = 2
      memory        = 4
      core_fraction = 20
      disk_size     = 20
      disk_type     = "network-hdd"
    }
  }
  description = "Ресурсы ВМ"
}

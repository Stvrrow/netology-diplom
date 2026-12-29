variable "env_name" {
  type        = string
  description = "Название окружения"
}

variable "folder_id" {
  type        = string
  description = "ID каталога"
}

variable "subnets" {
  type = map(object({
    zone = string
    cidr = string
  }))
  description = "Подсети VPC"
}

variable "private_subnets" {
  type        = set(string)
  description = "Подсети с выходом через NAT"
}

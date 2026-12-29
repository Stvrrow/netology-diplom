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

variable "state_bucket_name" {
  type        = string
  description = "Имя бакета"
}

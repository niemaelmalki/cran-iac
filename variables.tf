variable "project_name" {
  type        = string
  description = "Préfixe des ressources"
  default     = "cran"
}
variable "python_image" {
  type    = string
  default = "python:3.12-alpine"
}
variable "fronthaul_subnet" {
  type    = string
  default = "172.20.0.0/24"
}
variable "midhaul_subnet" {
  type    = string
  default = "172.21.0.0/24"
}
variable "ru_count" {
  type        = number
  description = "Nombre de Radio Units (scale-out)"
  default     = 1
  validation {
    condition     = var.ru_count >= 1 && var.ru_count <= 5
    error_message = "ru_count doit être compris entre 1 et 5."
  }
}
variable "memory_mb" {
  type        = number
  description = "Quota mémoire par conteneur (MB)"
  default     = 128
}


variable "azure_region" {
  type        = string
  description = "Región de Azure donde se crean los recursos"
  default     = "eastus"
}

variable "tamano_vm" {
  type        = string
  description = "Tamaño de la máquina virtual (económico / capa gratuita)"
  default     = "Standard_B1s"
}

# Requerida por azurerm 4.x (se define en terraform.tfvars)
variable "subscription_id" {
  type        = string
  description = "ID de la suscripción de Azure"
}

variable "ssh_public_key_path" {
  type        = string
  description = "Ruta de la llave pública SSH"
  default     = "~/.ssh/id_rsa.pub"
}

variable "project" {
  type    = string
  default = "dsolab"
}

variable "env" {
  type    = string
  default = "dev"
}

variable "owner" {
  type = string
}

variable "ttl" {
  type    = string
  default = "1d"
}

variable "location" {
  type    = string
  default = "eastus"
  validation {
    condition     = contains(["eastus"], var.location)
    error_message = "Región je vedomé rozhodnutie. Zmena vyžaduje ADR."
  }
}

variable "vm_size" {
  type    = string
  default = "Standard_D2s_v4"
}

variable "image_version" {
  type        = string
  description = "Presná verzia image z Compute Gallery (pripnutá, bez 'latest')"
}

variable "admin_ssh_public_key" {
  type = string
  validation {
    condition     = can(regex("^ssh-(ed25519|rsa) ", var.admin_ssh_public_key))
    error_message = "Očakávam verejný SSH kľúč (ssh-ed25519 ...)."
  }
}

variable "data_disk_size_gb" {
  type    = number
  default = 64
}

variable "enable_bastion" {
  type    = bool
  default = false
}

variable "trusted_launch" {
  type    = bool
  default = true
}

variable "encryption_at_host" {
  type    = bool
  default = true
}

variable "key_vault_name" {
  type = string
}

variable "foundation_rg" {
  type    = string
  default = "rg-dsolab-foundation"
}

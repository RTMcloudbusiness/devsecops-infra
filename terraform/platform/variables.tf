variable "project" {
  type    = string
  default = "dsolab"
}

variable "location" {
  type    = string
  default = "eastus"
  validation {
    condition     = contains(["eastus"], var.location)
    error_message = "Región je vedomé rozhodnutie. Zmena vyžaduje ADR a úpravu tejto validácie."
  }
}

variable "owner" {
  type = string
}

variable "env" {
  type = string
  validation {
    condition     = contains(["dev", "stage", "prod"], var.env)
    error_message = "env musí byť dev, stage alebo prod."
  }
}

variable "ttl" {
  type    = string
  default = "7d"
}

variable "kubernetes_version" {
  type        = string
  description = "Minor verzia, napr. 1.33 (patche rieši automatic_upgrade_channel)"
}

variable "system_vm_size" {
  type    = string
  default = "Standard_D2ds_v4"
}

variable "spot_vm_size" {
  type    = string
  default = "Standard_D2ds_v4"
}

variable "os_disk_type" {
  type    = string
  default = "Ephemeral"
  validation {
    condition     = contains(["Ephemeral", "Managed"], var.os_disk_type)
    error_message = "os_disk_type musí byť Ephemeral alebo Managed."
  }
}

variable "os_disk_size_gb" {
  type    = number
  default = 30
}

variable "system_max_count" {
  type    = number
  default = 1
}

variable "spot_max_count" {
  type    = number
  default = 1
}

variable "restrict_api" {
  type    = bool
  default = true
}

variable "api_authorized_cidrs" {
  type      = list(string)
  sensitive = true
  default   = []
}

variable "cluster_admin_object_id" {
  type = string
  validation {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", var.cluster_admin_object_id))
    error_message = "Očakávam object ID (GUID) používateľa."
  }
}

variable "acr_name" {
  type = string
}

variable "foundation_rg" {
  type = string
}

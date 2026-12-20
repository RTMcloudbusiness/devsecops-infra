variable "project" {
  type    = string
  default = "dsolab"
}

variable "location" {
  type    = string
  default = "eastus"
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
  default = "Standard_D2s_v5"
}

variable "spot_vm_size" {
  type    = string
  default = "Standard_D2s_v5"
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

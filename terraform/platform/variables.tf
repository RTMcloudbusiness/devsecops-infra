variable "project" {
  type    = string
  default = "dsolab"
}

variable "location" {
  type    = string
  default = "westeurope"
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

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

variable "monthly_budget" {
  type    = number
  default = 60
}

variable "budget_email" {
  type      = string
  sensitive = true
}

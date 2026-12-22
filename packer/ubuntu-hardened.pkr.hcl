packer {
  required_plugins {
    azure = {
      source  = "github.com/hashicorp/azure"
      version = "~> 2.0"
    }
  }
}

variable "subscription_id" { type = string }
variable "image_version" { type = string }

variable "location" {
  type    = string
  default = "eastus"
}

variable "build_rg" {
  type    = string
  default = "rg-dsolab-imagebuild"
}

variable "gallery_rg" {
  type    = string
  default = "rg-dsolab-foundation"
}

variable "gallery_name" {
  type    = string
  default = "gal_dsolab"
}

variable "image_name" {
  type    = string
  default = "ubuntu-24-04-hardened"
}

variable "vm_size" {
  type    = string
  default = "Standard_D2s_v4"
}

variable "lynis_min" {
  type    = number
  default = 65
}

variable "scan_fail" {
  type    = bool
  default = false
}

source "azure-arm" "ubuntu" {
  use_azure_cli_auth = true
  subscription_id    = var.subscription_id

  build_resource_group_name         = var.build_rg
  managed_image_name                = "mi-ubuntu-hardened-${replace(var.image_version, ".", "-")}"
  managed_image_resource_group_name = var.build_rg

  os_type         = "Linux"
  image_publisher = "Canonical"
  image_offer     = "ubuntu-24_04-lts"
  image_sku       = "server"
  vm_size         = var.vm_size

  communicator = "ssh"
  ssh_username = "packer"

  shared_image_gallery_destination {
    subscription         = var.subscription_id
    resource_group       = var.gallery_rg
    gallery_name         = var.gallery_name
    image_name           = var.image_name
    image_version        = var.image_version
    replication_regions  = [var.location]
    storage_account_type = "Standard_LRS"
  }

  azure_tags = {
    project = "dsolab"
    layer   = "image-build"
    ttl     = "1d"
  }
}

build {
  sources = ["source.azure-arm.ubuntu"]

  provisioner "shell" {
    execute_command = "chmod +x {{ .Path }}; {{ .Vars }} sudo -E bash '{{ .Path }}'"
    scripts = [
      "packer/scripts/10-base.sh",
      "packer/scripts/20-harden.sh",
      "packer/scripts/assert.sh",
    ]
  }

  provisioner "shell" {
    execute_command  = "chmod +x {{ .Path }}; {{ .Vars }} sudo -E bash '{{ .Path }}'"
    environment_vars = ["LYNIS_MIN=${var.lynis_min}", "SCAN_FAIL=${var.scan_fail}"]
    script           = "packer/scripts/40-scan.sh"
  }

  provisioner "file" {
    direction   = "download"
    source      = "/tmp/reports/"
    destination = "packer/reports/"
  }

  provisioner "shell" {
    execute_command = "chmod +x {{ .Path }}; {{ .Vars }} sudo -E sh '{{ .Path }}'"
    inline_shebang  = "/bin/sh -x"
    inline = [
      "apt-get clean",
      "rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /root/.cache",
      "cloud-init clean --logs",
      "/usr/sbin/waagent -force -deprovision+user && export HISTSIZE=0 && sync",
    ]
  }
}

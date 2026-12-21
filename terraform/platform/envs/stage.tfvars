env                = "stage"
ttl                = "3d"
location           = "eastus"
kubernetes_version = "1.36"
restrict_api       = true

system_vm_size  = "Standard_D2ds_v4"
spot_vm_size    = "Standard_D2ds_v4"
os_disk_type    = "Ephemeral"
os_disk_size_gb = 30

system_max_count = 1
spot_max_count   = 1

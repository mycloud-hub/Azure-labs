
resource "tls_private_key" "ssh-private-key" {
  algorithm = "RSA"
  rsa_bits = 4096
}
resource "azurerm_orchestrated_virtual_machine_scale_set" "vmss-project" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = "vmss-web"
  sku_name = "Standard_D2s_v4"
  instances = 3
  platform_fault_domain_count = 1
  zones = [ "1" ]

  user_data_base64 = base64encode(file("${path.module}/user-data.sh"))

  os_profile {
    linux_configuration {
      disable_password_authentication = true
      admin_username = "azureuser"
      admin_ssh_key {
        username = "azureuser"
        public_key = tls_private_key.ssh-private-key.public_key_openssh
      }
    }
  }

  source_image_reference {
    publisher = "Canonical"
    offer = "0001-com-ubuntu-server-jammy"
    sku = "22_04-LTS-gen2"
    version = "latest"
  }

  os_disk {
    storage_account_type = "Premium_LRS"
    caching = "ReadWrite"
  }

  network_interface {
    name = "vmss-nic"
    primary = true
    
    ip_configuration {
      name = "nic-ip"
      primary = true
      subnet_id = azurerm_subnet.vnet-subnet.id
      load_balancer_backend_address_pool_ids = [azurerm_lb_backend_address_pool.lb-backend.id]
    }
  }

  boot_diagnostics {
    storage_account_uri = ""
  }
}
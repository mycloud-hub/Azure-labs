
#Create Virtal Machine 1
resource "azurerm_public_ip" "public-ip-vm1" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = "vm1-pip"
  allocation_method = "Static"
  sku = "Standard"
}

resource "azurerm_network_interface" "nic1" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = "vm1-nic"
  ip_configuration {
    name = "vm1-nic-ip"
    subnet_id = azurerm_subnet.vnet1-subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.public-ip-vm1.id
  }

}

resource "azurerm_linux_virtual_machine" "vm1" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = "vm1-peer"
  network_interface_ids = [ azurerm_network_interface.nic1.id ]
  size = "Standard_D2s_v4"

  source_image_reference {
    offer = "0001-com-ubuntu-server-jammy"
    publisher = "Canonical"
    sku = "22_04-lts-gen2"
    version = "latest"        
  }

  admin_username = "vm1-machine"
  admin_ssh_key {
    username = "vm1-machine"
    public_key = file("D:\\Azure_Terraform_Projects\\vnet-peering\\id1_rsa.pub")
  }

  os_disk {
    caching = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

}

#Create Virtual Machine 2
resource "azurerm_public_ip" "public-ip-vm2" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = "vm2-pip"
  allocation_method = "Static"
  sku = "Standard"
}

resource "azurerm_network_interface" "nic2" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = "vm2-nic"
  ip_configuration {
    name = "vm2-nic-ip"
    subnet_id = azurerm_subnet.vnet2-subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.public-ip-vm2.id
  }

}

resource "azurerm_linux_virtual_machine" "vm2" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = "vm2-peer"
  network_interface_ids = [ azurerm_network_interface.nic2.id ]
  size = "Standard_D2s_v4"

  source_image_reference {
    offer = "0001-com-ubuntu-server-jammy"
    publisher = "Canonical"
    sku = "22_04-lts-gen2"
    version = "latest"        
  }

  admin_username = "vm2-machine"
  admin_ssh_key {
    username = "vm2-machine"
    public_key = file("D:\\Azure_Terraform_Projects\\vnet-peering\\id2_rsa.pub")
  }

  os_disk {
    caching = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

}

resource "azurerm_network_security_group" "nsg" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = "vm-nsg"

   security_rule {
    name                       = "allow-ssh"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "136.185.144.79/32"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "allow-icmp-vnet"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Icmp"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface_security_group_association" "nic1-nsg" {
  network_interface_id = azurerm_network_interface.nic1.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_network_interface_security_group_association" "nic2-nsg" {
  network_interface_id = azurerm_network_interface.nic2.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

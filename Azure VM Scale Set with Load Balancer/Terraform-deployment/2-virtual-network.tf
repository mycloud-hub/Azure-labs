
#Create Virtual Network (VNet) & Subnet
resource "azurerm_virtual_network" "virtual-network" {
  resource_group_name = azurerm_resource_group.resource-group.name
  name = var.virtual_network_name
  location = azurerm_resource_group.resource-group.location
  address_space = var.vnet-address_space

}

resource "azurerm_subnet" "vnet-subnet" {
  resource_group_name = azurerm_resource_group.resource-group.name
  virtual_network_name = azurerm_virtual_network.virtual-network.name
  name = var.subnet-name
  address_prefixes = var.subnet-address_prefixes
}


#Create the Network Security Group (NSG) and Inbound Security Rules:
resource "azurerm_network_security_group" "nsg" {
    resource_group_name = azurerm_resource_group.resource-group.name
    location = azurerm_resource_group.resource-group.location
    name = var.nsg-name

    dynamic "security_rule" {
      for_each = var.nsg-inbound-rules
      content {
        name = security_rule.value.name
        direction = security_rule.value.direction
        priority = security_rule.value.priority
        source_address_prefix = security_rule.value.source_address_prefix
        source_port_range = security_rule.value.source_port_range
        destination_address_prefix = security_rule.value.destination_address_prefix
        destination_port_range = security_rule.value.destination_port_range
        protocol = security_rule.value.protocol
        access = security_rule.value.access
      }
    }
  
}

#Associate the NSG with the Subnet:
resource "azurerm_subnet_network_security_group_association" "nsg-subnet" {
  network_security_group_id = azurerm_network_security_group.nsg.id
  subnet_id = azurerm_subnet.vnet-subnet.id
}
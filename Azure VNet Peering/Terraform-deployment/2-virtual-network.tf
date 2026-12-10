#Create Virtual Network 1 and Subnet
resource "azurerm_virtual_network" "vnet1" {
     resource_group_name = azurerm_resource_group.resource-group.name
     location = azurerm_resource_group.resource-group.location
     name = "vnet1-peer"
     address_space = [ "10.0.0.0/16" ]
}

resource "azurerm_subnet" "vnet1-subnet" {
  resource_group_name = azurerm_resource_group.resource-group.name
  name = "vnet1-peer-subnet"
  virtual_network_name = azurerm_virtual_network.vnet1.name
  address_prefixes = [ "10.0.0.0/24" ]
}

#Create Virtual Network 2 and Subnet
resource "azurerm_virtual_network" "vnet2" {
     resource_group_name = azurerm_resource_group.resource-group.name
     location = azurerm_resource_group.resource-group.location
     name = "vnet2-peer"
     address_space = [ "10.1.0.0/16" ]
}

resource "azurerm_subnet" "vnet2-subnet" {
  resource_group_name = azurerm_resource_group.resource-group.name
  name = "vnet2-peer-subnet"
  virtual_network_name = azurerm_virtual_network.vnet2.name
  address_prefixes = [ "10.1.0.0/24" ]
}

#create peering from Vnet1 to Vnet2
resource "azurerm_virtual_network_peering" "vnet1-peering" {
  resource_group_name = azurerm_resource_group.resource-group.name
  name = "vnet1-peer-vnet2"
  virtual_network_name = azurerm_virtual_network.vnet1.name
  remote_virtual_network_id = azurerm_virtual_network.vnet2.id
}

#create peering from Vnet2 to Vnet1
resource "azurerm_virtual_network_peering" "vnet2-peering" {
  resource_group_name = azurerm_resource_group.resource-group.name
  name = "vnet2-peer-vnet1"
  virtual_network_name = azurerm_virtual_network.vnet2.name
  remote_virtual_network_id = azurerm_virtual_network.vnet1.id
}
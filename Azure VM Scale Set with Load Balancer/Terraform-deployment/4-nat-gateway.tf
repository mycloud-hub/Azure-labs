
#Create the Public IP for the NAT Gateway
resource "azurerm_public_ip" "ip-nat-gw" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = "vmss-nat-pip"
  allocation_method = "Static"
  sku = "Standard"
}

#Create the NAT Gateway
resource "azurerm_nat_gateway" "nat-gateway" {
  resource_group_name = azurerm_resource_group.resource-group.name
  name = "vmss-nat-gw"
  location = azurerm_resource_group.resource-group.location
  sku_name = "Standard"
  idle_timeout_in_minutes = 10
}

#Associate NAT Gateway with Subnet
resource "azurerm_subnet_nat_gateway_association" "nat-subnet" {
  nat_gateway_id = azurerm_nat_gateway.nat-gateway.id
  subnet_id = azurerm_subnet.vnet-subnet.id
}

#Add NAT Gateway with Public IP
resource "azurerm_nat_gateway_public_ip_association" "nat-public-ip" {
  nat_gateway_id = azurerm_nat_gateway.nat-gateway.id
  public_ip_address_id = azurerm_public_ip.ip-nat-gw.id
}
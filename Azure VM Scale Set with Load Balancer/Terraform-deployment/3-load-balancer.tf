
#Create the Public IP for the Load Balancer
resource "azurerm_public_ip" "ip-lb" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = var.public-ip-lb
  allocation_method = "Static"
  sku = "Standard"
}

#Create the Load Balancer & Frontend IP Configuration
resource "azurerm_lb" "load-balancer" {
  resource_group_name = azurerm_resource_group.resource-group.name
  location = azurerm_resource_group.resource-group.location
  name = var.loadbalancer
  sku = "Standard"
  
  frontend_ip_configuration {
    name = "vmss-lb-frontend"
    public_ip_address_id = azurerm_public_ip.ip-lb.id  #selecting the existing public ip address
  }
}
#Load Balancer Backend Pool configuration
resource "azurerm_lb_backend_address_pool" "lb-backend" {
  loadbalancer_id = azurerm_lb.load-balancer.id
  name = "vmss-backend-pool"
}
#Load Balancer Rule
resource "azurerm_lb_rule" "lb-rule" {
  name = "http-lb-rule"
  frontend_ip_configuration_name = azurerm_lb.load-balancer.frontend_ip_configuration[0].name
  backend_address_pool_ids = [azurerm_lb_backend_address_pool.lb-backend.id]
  protocol = "Tcp"
  frontend_port = 80
  backend_port = 80
  loadbalancer_id = azurerm_lb.load-balancer.id
  probe_id = azurerm_lb_probe.lb-health-probe.id
}

#Health Probe
resource "azurerm_lb_probe" "lb-health-probe" {
  name = "http-probe"
  loadbalancer_id = azurerm_lb.load-balancer.id
  port = 80
  protocol = "Http"
  request_path = "/"

}

#Add the Inbound NAT Rule for SSH
resource "azurerm_lb_nat_rule" "lb-nat-rule" {
  name = "ssh-nat-rule"
  resource_group_name = azurerm_resource_group.resource-group.name
  loadbalancer_id = azurerm_lb.load-balancer.id 
  protocol = "Tcp"
  frontend_ip_configuration_name = azurerm_lb.load-balancer.frontend_ip_configuration[0].name
  frontend_port_start = 50000
  frontend_port_end = 50119
  backend_port = 22
  backend_address_pool_id = azurerm_lb_backend_address_pool.lb-backend.id

}
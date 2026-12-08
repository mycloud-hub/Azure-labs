resource_group_name = "vmss-rg"
location = "eastus"

virtual_network_name = "vmss-vnet"
vnet-address_space = [ "10.0.0.0/16" ]
subnet-name = "vmss-subnet"
subnet-address_prefixes = [ "10.0.0.0/20" ]

nsg-name = "vmss-nsg"

nsg-inbound-rules = [ {
    name = "Allow-http"
    direction = "Inbound"
    priority = 100
    source_address_prefix = "*" 
    source_port_range = "*" 
    destination_address_prefix = "*" 
    destination_port_range = "80" 
    protocol = "Tcp"
    access = "Allow" 
},
{
    name = "Allow-https"
    direction = "Inbound"
    priority = 110
    source_address_prefix = "*" 
    source_port_range = "*" 
    destination_address_prefix = "*" 
    destination_port_range = "443" 
    protocol = "Tcp"
    access = "Allow"
},
{
    name = "Allow-ssh"
    direction = "Inbound"
    priority = 120
    source_address_prefix = "*" 
    source_port_range = "*" 
    destination_address_prefix = "*" 
    destination_port_range = "22" 
    protocol = "Tcp"
    access = "Allow"
} ] 

public-ip-lb = "vmss-lb-pip"

loadbalancer = "vmss-lb"
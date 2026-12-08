variable "resource_group_name" {
    type = string
    description = "Resource Group Name"  
}

variable "location" {
    type = string
    description = "Location for the resources"
}

variable "virtual_network_name" {
    type = string  
    description = "Virtual Network Name"
}

variable "vnet-address_space" {
    type = list(string)  
    description = "IP Address for the Virtual Network"
}

variable "subnet-name" {
    type = string
    description = "Subnet Name"  
}

variable "subnet-address_prefixes" {
  type = list(string)
  description = "IP Address for the Subnet"
}

variable "nsg-name" {
  type = string
  description = "Network Security Group Name"
}

variable "nsg-inbound-rules" {
  type = list(object({
    name = string
    direction = string
    priority = number
    source_address_prefix = string #Source
    source_port_range = string #Source Port Range
    destination_address_prefix = string #Destination
    destination_port_range = string #Destination Port Range
    protocol = string
    access = string #Action
  }))
  description = "Network Security Group Inbound Rules"
}

variable "public-ip-lb" {
  type = string
  description = "Public IP Name for the Load Balancer"
}
variable "loadbalancer" {
  type = string
  description = "Load Balancer Name"
}
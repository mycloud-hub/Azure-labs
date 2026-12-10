
output "vm1-public-ip" {
  value = "VM1 Public IP Address: ${azurerm_public_ip.public-ip-vm1.ip_address}"
}

output "vm2-public-ip" {
  value = "VM2 Public IP Address: ${azurerm_public_ip.public-ip-vm2.ip_address}"
}

output "vm1-private-ip" {
  value = "VM1 Private IP Address: ${azurerm_network_interface.nic1.private_ip_address}"
}

output "vm2-private-ip" {
  value = "VM2 Private IP Address: ${azurerm_network_interface.nic2.private_ip_address}"
}

output "load-balancer-ip" {
  value = "http://${azurerm_public_ip.ip-lb.ip_address}"
}
output "application_gateway_public_ip" {
  description = "Public IP address of Application Gateway"
  value       = azurerm_public_ip.appgw.ip_address
}
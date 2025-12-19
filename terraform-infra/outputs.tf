output "application_gateway_public_ip" {
  description = "Public IP address of Application Gateway"
  value       = azurerm_public_ip.appgw.ip_address
}

output "vm_private_ip" {
  description = "Private IP address of the VM"
  value       = azurerm_network_interface.nic.private_ip_address
}

output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.rg.name
}
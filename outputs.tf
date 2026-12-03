# ---------------------------------------------------------------
# 9. Output: IP pública de la VM
# ---------------------------------------------------------------
output "ip_publica_vm" {
  description = "Dirección IP pública asignada a la VM"
  value       = azurerm_public_ip.pip.ip_address
}

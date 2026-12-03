# ---------------------------------------------------------------
# 1. Configuración de Terraform: bloqueo de versión del proveedor
# ---------------------------------------------------------------
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# ---------------------------------------------------------------
# 2. Proveedor
# ---------------------------------------------------------------
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# ---------------------------------------------------------------
# 3. Grupo de recursos
# ---------------------------------------------------------------
resource "azurerm_resource_group" "rg" {
  name     = "rg-techustart-dev"
  location = var.azure_region
}

# ---------------------------------------------------------------
# 4. Red básica: VNet, Subnet, IP pública
# ---------------------------------------------------------------
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-techustart"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = "subnet-dev"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "pip" {
  name                = "pip-techustart"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# ---------------------------------------------------------------
# 5. Grupo de seguridad de red: solo HTTP (80) entrante
# ---------------------------------------------------------------
resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-techustart"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "Allow-HTTP-80"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# ---------------------------------------------------------------
# 6. Interfaz de red: subred + IP pública (+ NSG)
# ---------------------------------------------------------------
resource "azurerm_network_interface" "nic" {
  name                = "nic-techustart"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}

resource "azurerm_network_interface_security_group_association" "nic_nsg" {
  network_interface_id      = azurerm_network_interface.nic.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

# ---------------------------------------------------------------
# 7. Máquina virtual Linux (Ubuntu Server 22.04 LTS de Canonical)
# ---------------------------------------------------------------
resource "azurerm_linux_virtual_machine" "vm" {
  name                = "vm-techustart-dev"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = var.tamano_vm
  admin_username      = "azureuser"

  network_interface_ids = [azurerm_network_interface.nic.id]

  # Credenciales SSH básicas (llave pública)
  admin_ssh_key {
    username   = "azureuser"
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # -------------------------------------------------------------
  # 8. Automatización: script Bash en Base64 que instala Apache
  # -------------------------------------------------------------
  custom_data = base64encode(<<-EOT
    #!/bin/bash
    sudo apt update && sudo apt install apache2 -y
    echo "<h1>TechUStart - Servidor desplegado con Terraform</h1>" | sudo tee /var/www/html/index.html
  EOT
  )
}

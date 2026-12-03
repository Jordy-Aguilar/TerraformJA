# Informe: Servidor web en Azure con Terraform (TechUStart)

**Objetivo:** automatizar con Terraform la creación de una VM Linux en Azure con acceso web (puerto 80) y Apache instalado automáticamente, con la versión del proveedor bloqueada para que el código no se rompa por actualizaciones.

## 1. Archivos del proyecto
| Archivo | Contenido |
|---|---|
| `variables.tf` | `azure_region` (default `eastus`), `tamano_vm` (default `Standard_B1s`), más `subscription_id` y `ssh_public_key_path` |
| `main.tf` | Bloque `terraform` (provider `azurerm ~> 4.0`), provider con `features {}`, resource group, VNet, subred, IP pública, NSG (solo puerto 80), NIC, VM Ubuntu y `custom_data` en Base64 |
| `outputs.tf` | Output `ip_publica_vm` |
| `.terraform.lock.hcl` | Fija la versión exacta del provider (azurerm 4.81.0) |
| `terraform.tfvars.example` | Ejemplo de valores locales |

## 2. Cambio respecto al enunciado
La suscripción **Azure for Students** tiene una política que solo permite las regiones `canadacentral`, `brazilsouth`, `northcentralus`, `westus3` y `chilecentral`, y en ellas no existe `Standard_B1s`. Por eso el despliegue real usó `northcentralus` y `Standard_B2ats_v2` (la opción x86 más económica disponible). Los **valores por defecto de `variables.tf` siguen siendo `eastus` y `Standard_B1s`**, como pide la tarea; en `terraform.tfvars` se sobrescriben.

## 3. Evidencias paso a paso

### 3.1 Sesión en Azure (suscripción Azure for Students activa)
![az account](capturas/01-az-account.png)

### 3.2 `terraform init`: descarga el provider `azurerm ~> 4.0` y crea el lock file
![init](capturas/02-init.png)

### 3.3 `terraform validate`: la configuración es válida
![validate](capturas/03-validate.png)

### 3.4 `terraform plan`: 8 recursos a crear y output con la IP
![plan](capturas/04-plan.png)

### 3.5 `terraform apply`: recursos creados y output de la IP pública
![apply](capturas/05-apply.png)

### 3.6 Apache funcionando (respuesta HTTP 200 desde la IP pública, instalado por `custom_data`)
![apache](capturas/06-apache-curl.png)

### 3.7 Recursos creados en Azure (grupo `rg-techustart-dev`)
![recursos](capturas/07-recursos-azure.png)

### 3.8 Output con la IP pública
![output](capturas/08-output.png)

### 3.9 VM: tamaño y imagen Ubuntu Server 22.04 de Canonical
![vm](capturas/09-vm.png)

### 3.10 NSG: solo el puerto 80 (HTTP) entrante
![nsg](capturas/10-nsg.png)

### 3.11 `terraform destroy`: se eliminan los 8 recursos para no gastar crédito
![destroy](capturas/11-destroy.png)

### 3.12 Apache en el navegador (captura real): `http://52.162.233.6`
![apache navegador](capturas/12-apache-navegador.png)

### 3.13 Portal de Azure (captura real): grupo `rg-techustart-dev` con VM, disco, NIC, NSG, VNet e IP pública
![portal](capturas/13-portal-recursos.png)

## 4. Conclusión
Con `terraform init/plan/apply` se levanta una VM Ubuntu con Apache accesible por el puerto 80, y la IP se imprime como output. El bloqueo `~> 4.0` y el archivo `.terraform.lock.hcl` evitan que el código se rompa por actualizaciones del provider. Con `terraform destroy` se limpia todo.

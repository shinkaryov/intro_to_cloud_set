resource "azurerm_network_interface" "nic" {
  name                = "nic-nginx"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.backend.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                  = "vm-nginx"
  location              = azurerm_resource_group.rg.location
  resource_group_name   = azurerm_resource_group.rg.name
  network_interface_ids = [azurerm_network_interface.nic.id]
  size                  = "Standard_B1s"

  os_disk {
    name                 = "osdisk-nginx"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  admin_username                  = "azureuser"
  disable_password_authentication = true

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  # Install Docker and run Nginx container
  custom_data = base64encode(<<-EOF
    #!/bin/bash
    set -e

    # Update and install Docker
    apt-get update
    apt-get install -y docker.io

    # Start and enable Docker
    systemctl start docker
    systemctl enable docker

    # Run Nginx container
    docker run -d -p 80:80 --name nginx-app --restart always nginx:latest

    # Wait for container to start
    sleep 5

    # Create custom index page
    docker exec nginx-app bash -c 'echo "<html><head><title>Azure Final Project</title></head><body><h1>Hello from Azure Final Project</h1><p>This container is running on Azure VM behind Application Gateway</p></body></html>" > /usr/share/nginx/html/index.html'
  EOF
  )

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
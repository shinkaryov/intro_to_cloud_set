# vm2.tf - Second VM
resource "azurerm_network_interface" "nic2" {
  name                = "nic-nginx-2"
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

resource "azurerm_linux_virtual_machine" "vm2" {
  name                  = "vm-nginx-2"
  location              = azurerm_resource_group.rg.location
  resource_group_name   = azurerm_resource_group.rg.name
  network_interface_ids = [azurerm_network_interface.nic2.id]
  size                  = "Standard_B1s"

  os_disk {
    name                 = "osdisk-nginx-2"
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

  custom_data = base64encode(<<-EOF
    #!/bin/bash
    set -e

    # Update and install Docker
    apt-get update
    apt-get install -y docker.io

    # Start and enable Docker
    systemctl start docker
    systemctl enable docker

    # Add azureuser to docker group
    usermod -aG docker azureuser

    # Run Nginx container
    docker run -d -p 80:80 --name nginx-app --restart always nginx:latest

    # Wait for container to start
    sleep 5

    # Create custom index page with VM-2 identifier
    docker exec nginx-app bash -c 'echo "<html><head><title>Azure Final Project</title><style>body{font-family:Arial,sans-serif;margin:40px;background:#f0f0f0}.container{background:white;padding:30px;border-radius:10px;box-shadow:0 2px 10px rgba(0,0,0,0.1)}.vm-id{color:#0078d4;font-size:24px;font-weight:bold}h1{color:#333}</style></head><body><div class=\"container\"><h1>Hello from Azure Final Project</h1><p>This container is running on <span class=\"vm-id\">VM-2</span> behind Application Gateway</p><p>Private IP: <span class=\"vm-id\">'$(hostname -I | awk '{print $1}')'</span></p><p>Hostname: <span class=\"vm-id\">'$(hostname)'</span></p></div></body></html>" > /usr/share/nginx/html/index.html'
EOF
  )

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    VMNumber    = 2
  }
}

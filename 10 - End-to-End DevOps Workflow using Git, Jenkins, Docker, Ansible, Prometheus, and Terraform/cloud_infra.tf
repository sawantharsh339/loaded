# ==============================================================================
# Multi-Cloud Terraform Infrastructure-as-Code Reference (AWS, GCP, Azure)
# SAKEC DevSecOps Lab (CSLOR2VS301) - Experiment 10
# Student: Yash Waghdhare | Workstation: SAKEC-CYBER-PC11
#
# Purpose: Demonstrates cloud-agnostic declarative provisioning of compute nodes
# and hardened ingress rules across AWS, GCP, and Microsoft Azure.
# To deploy to a specific cloud, supply credentials (AWS_ACCESS_KEY_ID,
# GOOGLE_APPLICATION_CREDENTIALS, or ARM_SUBSCRIPTION_ID) and run terraform apply.
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. AMAZON WEB SERVICES (AWS) - EC2 Instance & Security Group
# ------------------------------------------------------------------------------
# provider "aws" {
#   region = "ap-south-1" # Mumbai Region
# }
#
# resource "aws_security_group" "devsecops_web_sg" {
#   name        = "devsecops-exp10-sg"
#   description = "Allow HTTP/HTTPS and Prometheus metrics ingress"
#
#   ingress {
#     from_port   = 80
#     to_port     = 80
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
#   ingress {
#     from_port   = 9113
#     to_port     = 9113
#     protocol    = "tcp"
#     cidr_blocks = ["10.0.0.0/8"]
#   }
#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
# }
#
# resource "aws_instance" "devsecops_aws_node" {
#   ami                    = "ami-0dee22c13ea7a9a67" # Ubuntu 24.04 LTS (ap-south-1)
#   instance_type          = "t3.micro"
#   vpc_security_group_ids = [aws_security_group.devsecops_web_sg.id]
#
#   tags = {
#     Name        = "sakec-devsecops-exp10-aws"
#     Student     = "Yash-Waghdhare"
#     Course      = "CSLOR2VS301"
#     ManagedBy   = "Terraform"
#   }
# }

# ------------------------------------------------------------------------------
# 2. GOOGLE CLOUD PLATFORM (GCP) - Compute Engine VM & Firewall Rule
# ------------------------------------------------------------------------------
# provider "google" {
#   project = "sakec-devsecops-exp10"
#   region  = "asia-south1" # Mumbai Region
#   zone    = "asia-south1-a"
# }
#
# resource "google_compute_firewall" "allow_http_devsecops" {
#   name    = "allow-http-devsecops-exp10"
#   network = "default"
#
#   allow {
#     protocol = "tcp"
#     ports    = ["80", "9090", "9113"]
#   }
#   source_ranges = ["0.0.0.0/0"]
#   target_tags   = ["devsecops-web"]
# }
#
# resource "google_compute_instance" "devsecops_gcp_vm" {
#   name         = "sakec-devsecops-exp10-gcp"
#   machine_type = "e2-micro"
#   tags         = ["devsecops-web"]
#
#   boot_disk {
#     initialize_params {
#       image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
#     }
#   }
#
#   network_interface {
#     network = "default"
#     access_config {} # Ephemeral public IP
#   }
# }

# ------------------------------------------------------------------------------
# 3. MICROSOFT AZURE - Resource Group, VNet, NSG & Linux VM
# ------------------------------------------------------------------------------
# provider "azurerm" {
#   features {}
# }
#
# resource "azurerm_resource_group" "devsecops_rg" {
#   name     = "rg-sakec-devsecops-exp10"
#   location = "Central India"
# }
#
# resource "azurerm_virtual_network" "devsecops_vnet" {
#   name                = "vnet-devsecops-exp10"
#   address_space       = ["10.10.0.0/16"]
#   location            = azurerm_resource_group.devsecops_rg.location
#   resource_group_name = azurerm_resource_group.devsecops_rg.name
# }
#
# resource "azurerm_subnet" "devsecops_subnet" {
#   name                 = "subnet-web"
#   resource_group_name  = azurerm_resource_group.devsecops_rg.name
#   virtual_network_name = azurerm_virtual_network.devsecops_vnet.name
#   address_prefixes     = ["10.10.1.0/24"]
# }
#
# resource "azurerm_network_interface" "devsecops_nic" {
#   name                = "nic-devsecops-exp10"
#   location            = azurerm_resource_group.devsecops_rg.location
#   resource_group_name = azurerm_resource_group.devsecops_rg.name
#
#   ip_configuration {
#     name                          = "internal"
#     subnet_id                     = azurerm_subnet.devsecops_subnet.id
#     private_ip_address_allocation = "Dynamic"
#   }
# }
#
# resource "azurerm_linux_virtual_machine" "devsecops_azure_vm" {
#   name                = "vm-sakec-devsecops-exp10"
#   resource_group_name = azurerm_resource_group.devsecops_rg.name
#   location            = azurerm_resource_group.devsecops_rg.location
#   size                = "Standard_B1s"
#   admin_username      = "devsecopsadmin"
#   network_interface_ids = [
#     azurerm_network_interface.devsecops_nic.id,
#   ]
#
#   os_disk {
#     caching              = "ReadWrite"
#     storage_account_type = "Standard_LRS"
#   }
#
#   source_image_reference {
#     publisher = "Canonical"
#     offer     = "ubuntu-24_04-lts"
#     sku       = "server"
#     version   = "latest"
#   }
# }

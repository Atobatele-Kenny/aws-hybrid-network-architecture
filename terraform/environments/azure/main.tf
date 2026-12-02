terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
provider "azurerm" {
  features {}
}
variable "location" {
  type    = string
  default = "eastus"
}
resource "azurerm_resource_group" "network" {
  name     = "rg-hybrid-reference"
  location = var.location
}
resource "azurerm_virtual_network" "network" {
  name                = "vnet-hybrid-reference"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  address_space       = ["10.30.0.0/16"]
}
resource "azurerm_subnet" "gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.network.name
  virtual_network_name = azurerm_virtual_network.network.name
  address_prefixes     = ["10.30.0.0/27"]
}
resource "azurerm_subnet" "workload" {
  name                 = "workload"
  resource_group_name  = azurerm_resource_group.network.name
  virtual_network_name = azurerm_virtual_network.network.name
  address_prefixes     = ["10.30.1.0/24"]
}
resource "azurerm_public_ip" "gateway" {
  count               = 2
  name                = "pip-hybrid-vpn-${count.index}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  allocation_method   = "Static"
  sku                 = "Standard"
}
resource "azurerm_virtual_network_gateway" "gateway" {
  name                = "vng-hybrid-reference"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  type                = "Vpn"
  vpn_type            = "RouteBased"
  active_active       = true
  enable_bgp          = true
  sku                 = "VpnGw1AZ"
  bgp_settings {
    asn = 65515
  }
  dynamic "ip_configuration" {
    for_each = azurerm_public_ip.gateway
    content {
      name                          = "gateway-${ip_configuration.key}"
      public_ip_address_id          = ip_configuration.value.id
      private_ip_address_allocation = "Dynamic"
      subnet_id                     = azurerm_subnet.gateway.id
    }
  }
}
output "gateway_public_ips" {
  value = azurerm_public_ip.gateway[*].ip_address
}

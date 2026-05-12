variable "project" {
  type    = string
  default = "aks-agic"
}

variable "location" {
  type    = string
  default = "brazilsouth"
}

variable "rg_name" {
  type    = string
  default = "rg-aks-agic-brazilsouth"
}

variable "vnet_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "subnet_aks_cidr" {
  type    = string
  default = "10.10.1.0/24"
}

variable "subnet_appgw_cidr" {
  type    = string
  default = "10.10.2.0/24"
}

variable "aks_name" {
  type    = string
  default = "aks-agic-bs"
}

variable "acr_name" {
  type    = string
  default = "acrakssamplebs01"
}

variable "dns_prefix" {
  type    = string
  default = "aksagicbs"
}

variable "node_count" {
  type    = number
  default = 2
}

variable "node_vm_size" {
  type    = string
  default = "Standard_DS2_v2"
}

variable "appgw_name" {
  type    = string
  default = "appgw-agic-bs"
}

variable "appgw_sku" {
  type    = string
  default = "Standard_v2" #
}

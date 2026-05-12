resource "azurerm_user_assigned_identity" "aks_uai" {
  name                = "uai-${var.project}-aks"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
}

resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = var.dns_prefix

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.aks_uai.id]
  }

  default_node_pool {
    name           = "system"
    node_count     = var.node_count
    vm_size        = var.node_vm_size
    vnet_subnet_id = azurerm_subnet.snet_aks.id
  }

  network_profile {
    network_plugin = "azure" # Azure CNI
  }

  # AGIC add-on (integração nativa)
  ingress_application_gateway {
    gateway_name = var.appgw_name
    subnet_id    = azurerm_subnet.snet_appgw.id
  }
}

# Permite que o AKS puxe imagens do ACR
resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}

# Importante: identidade do AGIC precisa permissão no subnet do AppGW (ex.: Network Contributor) 
# Observação: o "principal" exato do add-on pode variar; em alguns cenários você extrai via az aks show.
# Aqui deixo a role no subnet para a identidade do cluster, e você pode ajustar conforme sua realidade.
resource "azurerm_role_assignment" "agic_network_contributor" {
  scope                = azurerm_subnet.snet_appgw.id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}

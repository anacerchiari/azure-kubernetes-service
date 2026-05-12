# AKS + Application Gateway (AGIC) - Infrastructure as Code

IaC para deploy de AKS com Application Gateway Ingress Controller (AGIC add-on nativo) no Azure. Provisiona VNet, subnets dedicadas, AKS (Azure CNI), ACR, Application Gateway v2 e publica App1 e App2 via Ingress.

Região: Brazil South

![Terraform](https://img.shields.io/badge/IaC-Terraform-623CE4)
![Azure](https://img.shields.io/badge/Cloud-Azure-0078D4)
![AKS](https://img.shields.io/badge/Kubernetes-AKS-326CE5)
![AGIC](https://img.shields.io/badge/Ingress-AGIC-00A4EF)
![License](https://img.shields.io/badge/License-MIT-green)

## Arquitetura

```text
Internet → AppGW(appgw-agic-bs) [80/443]
         ↓ (AGIC observa Ingress)
AKS(aks-agic-bs) → Pods App1(/app1) | App2(/app2)
```

![alt text](docs/architecture.png)

## Mapeamento: Diagrama → Terraform / Kubernetes

| Elemento na Imagem     | Terraform / Kubernetes           | ✅ Status                   |
|------------------------|----------------------------------|----------------------------|
| 👤 Usuário → AppGW     | Internet → AppGW IP público      | ✅ appgw-agic-bs            |
| 🟦 Application Gateway | appgw-agic-bs Standard_v2        | ✅ AGIC add-on              |
| 🔷 Routing Rules       | Kubernetes Ingress /app1 /app2   | ✅ k8s/ingress.yaml         |
| 🟦 VNet                | vnet-aks-agic (10.10.0.0/16)       | ✅ infra/network.tf         |
| 🟨 ACR                 | acrakssamplebs01.azurecr.io      | ✅ infra/acr.tf             |
| 🟦 AKS                 | aks-agic-bs (2 nodes)            | ✅ infra/aks.tf             |
| 📦 Pods/Containers     | app1, app2 deployments           | ✅ k8s/app1-deployment.yml  |
| 🔗 AGIC                | ingress_application_gateway      | ✅ Terraform AKS add-on     |

## Componentes

| Componente           | Nome                        | Detalhes                                                          | CIDR/IP              |
| -------------------- | --------------------------- | ----------------------------------------------------------------- | -------------------- |
| Resource Group       | rg-aks-agic-brazilsouth     | Todos os recursos no Brazil South                                 | -                    |
| Virtual Network      | vnet-aks-agic                 | VNet principal                                                    | 10.10.0.0/16         |
| Subnet AKS           | subnet-aks                  | Azure CNI (Subnet dedicada para nodes/pods) | 10.10.1.0/24         |
| Subnet AppGW         | subnet-appgw                | Subnet dedicada do Application Gateway | 10.10.2.0/24         |
| AKS Cluster          | aks-agic-bs                 | 2 nodes Standard_DS2_v2, UserAssignedIdentity, AGIC add-on nativo | -                    |
| Application Gateway  | appgw-agic-bs               | Standard_v2, gerenciado automaticamente pelo AGIC                 | IP público (outputs) |
| Container Registry   | acrakssamplebs01.azurecr.io | SKU Standard, role AcrPull para AKS                               | -                    |
| Kubernetes Namespace | apps                        | Namespace dedicado para App1/App2                                 | -                    |
| Deployments          | app1, app2                  | 2 réplicas cada, porta 3000→80                                    | Imagens ACR          |
| Services             | app1-svc, app2-svc          | ClusterIP, porta 80                                               | -                    |
| Ingress              | apps-ingress                | Class azure/application-gateway, paths /app1 e /app2              | -                    |

## Tecnologias

- Terraform + azurerm
- AKS (Azure CNI)
- Application Gateway v2
- AGIC (add-on nativo)
- Kubernetes YAML

## Pré-Requisitos

```bash
# Instalar
winget install Microsoft.AzureCLI HashiCorp.Terraform  # Windows
az aks install-cli

# Login
az login
az account set --subscription "SUA-SUBSCRIPTION"
```

## Deploy

### 1. Infra

```bash
cd infra/
terraform init
terraform plan -var="acr_name=seuacrunicobrazilsouth"
terraform apply
```

### 2. Credentials

```bash
az aks get-credentials -g rg-aks-agic-brazilsouth -n aks-agic-bs
```

### 3. Apps (build/push)

```bash
./scripts/build-push.sh
./scripts/deploy.sh
```

### 4. Teste

```bash
APPGW_IP=$(terraform -chdir=infra output -raw appgw_public_ip)

curl "http://${APPGW_IP}/app1"  # ✅ App1
curl "http://${APPGW_IP}/app2"  # ✅ App2
```

## Sites Oficiais

- https://learn.microsoft.com/pt-br/azure/aks/
- https://learn.microsoft.com/en-us/azure/application-gateway/
- https://learn.microsoft.com/en-us/azure/application-gateway/ingress-controller-overview
- https://learn.microsoft.com/en-us/azure/container-registry/
- https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs
- https://kubernetes.io/docs/

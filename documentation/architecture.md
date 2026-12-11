# Architecture & Resource Dependencies

## Platform Overview

`azure-k8s-infrastructure` provides the foundational Azure cloud layer for the **Azure Kubernetes Security & Threat Protection Platform**. All infrastructure is defined declaratively with **Terraform 1.9+** and the **AzureRM 4.x** provider, organized into reusable modules and isolated per-environment configurations.

## Separation of Responsibilities

The platform uses a three-repository model to enforce clean ownership boundaries:

| Repository | Owned Resources | Interface / Handoff |
| --- | --- | --- |
| **`azure-k8s-infrastructure`** | Resource Group, VNet, Subnets, NSGs, Log Analytics Workspace, ACR, User-Assigned Managed Identities, Azure RBAC Role Assignments, AKS Cluster & Node Pools, Azure Diagnostic Settings | Exposes `aks_cluster_name`, `aks_oidc_issuer_url`, `acr_login_server`, `log_analytics_workspace_id` |
| **`azure-k8s-security-platform`** | Kubernetes policy engines, threat detection agents, runtime security rules, and security alert/workbook rules | Consumes `aks_oidc_issuer_url` and `log_analytics_workspace_id` |
| **`azure-k8s-gitops`** | Argo CD installation/configuration, Helm releases, namespaces, and application workloads | Pulls images from `acr_login_server` via AKS `AcrPull` identity; never duplicated in Terraform |

## Module & Resource Dependency Graph

```mermaid
flowchart TD
  RG["azurerm_resource_group (per environment)"]

  subgraph NET["module.networking"]
    VNET["azurerm_virtual_network"]
    SNET_AKS["azurerm_subnet (aks_nodes)"]
    SNET_PE["azurerm_subnet (private_endpoints)"]
    NSG_AKS["azurerm_network_security_group (aks_nodes)"]
    NSG_PE["azurerm_network_security_group (private_endpoints)"]
    VNET --> SNET_AKS
    VNET --> SNET_PE
    SNET_AKS --> NSG_AKS
    SNET_PE --> NSG_PE
  end

  subgraph MON["module.monitoring"]
    LAW["azurerm_log_analytics_workspace"]
  end

  subgraph ACR_MOD["module.acr"]
    ACR["azurerm_container_registry (admin_enabled = false)"]
    DIAG_ACR["azurerm_monitor_diagnostic_setting (acr)"]
    ACR --> DIAG_ACR
  end

  subgraph AKS_MOD["module.aks"]
    UAI_CP["azurerm_user_assigned_identity (control_plane)"]
    UAI_KUBE["azurerm_user_assigned_identity (kubelet)"]
    RA_NET["Role: Network Contributor on aks_subnet"]
    RA_MIO["Role: Managed Identity Operator on kubelet UAI"]
    RA_ACR["Role: AcrPull on ACR"]
    AKS["azurerm_kubernetes_cluster (Entra ID + Azure RBAC + OIDC + Workload Identity)"]
    NP_WORK["azurerm_kubernetes_cluster_node_pool (workload)"]
    DIAG_AKS["azurerm_monitor_diagnostic_setting (aks)"]

    UAI_CP --> RA_NET
    UAI_CP --> RA_MIO
    UAI_KUBE --> RA_MIO
    UAI_KUBE --> RA_ACR
    RA_NET --> AKS
    RA_MIO --> AKS
    RA_ACR --> AKS
    AKS --> NP_WORK
    AKS --> DIAG_AKS
  end

  RG --> NET
  RG --> MON
  RG --> ACR_MOD
  RG --> AKS_MOD

  LAW --> DIAG_ACR
  LAW --> AKS
  LAW --> DIAG_AKS
  SNET_AKS --> RA_NET
  SNET_AKS --> AKS
  SNET_AKS --> NP_WORK
  ACR --> RA_ACR
```

## Module Breakdown

### 1. `terraform/modules/networking`
- Provisions an isolated `azurerm_virtual_network` per environment (e.g., `10.10.0.0/16` in `dev`).
- Creates two subnets per environment:
  - `aks_nodes` (`/20`, e.g., `10.10.0.0/20` in `dev`): Hosts AKS system and workload nodes using Azure CNI Overlay.
  - `private_endpoints` (`/24`, e.g., `10.10.16.0/24` in `dev`): Reserved for Private Endpoints (e.g., ACR or Key Vault private links).
- Associates dedicated Network Security Groups (`azurerm_network_security_group`) to both subnets with explicit allow rules and a catch-all `DenyAllOtherInbound` rule.

### 2. `terraform/modules/monitoring`
- Provisions a centralized `azurerm_log_analytics_workspace` (`PerGB2018` SKU, with environment-specific retention and daily ingestion cap).
- Serves as the sink for AKS Container Insights (`oms_agent` with MSI auth), AKS control plane audit/API logs, and ACR repository/login logs.

### 3. `terraform/modules/acr`
- Provisions an `azurerm_container_registry` with `admin_enabled = false` and `anonymous_pull_enabled = false`.
- Streams `ContainerRegistryRepositoryEvents`, `ContainerRegistryLoginEvents`, and `AllMetrics` to Log Analytics when `log_analytics_workspace_id` is provided.

### 4. `terraform/modules/aks`
- Creates two User-Assigned Managed Identities:
  - **Control Plane Identity (`control_plane`)**: Assigned `Network Contributor` on the AKS subnet and `Managed Identity Operator` on the kubelet identity.
  - **Kubelet Identity (`kubelet`)**: Assigned `AcrPull` on the ACR so nodes pull container images without registry credentials.
- Deploys `azurerm_kubernetes_cluster` with:
  - System node pool (`only_critical_addons_enabled = true`, `AzureLinux`, autoscaling, no node public IPs).
  - Separate User workload node pool (`azurerm_kubernetes_cluster_node_pool`) for application and security workloads.
  - Azure CNI Overlay with Cilium eBPF network policy (`network_plugin = "azure"`, `network_plugin_mode = "overlay"`, `network_policy = "cilium"`, `network_data_plane = "cilium"`).
  - Entra ID integration with Azure RBAC (`azure_rbac_enabled = true`) and `local_account_disabled = true`.
  - OIDC Issuer and Workload Identity enabled (`oidc_issuer_enabled = true`, `workload_identity_enabled = true`).
  - API server restricted via `authorized_ip_ranges` (or `private_cluster_enabled = true`).
  - Diagnostic settings forwarding `kube-apiserver`, `kube-audit`, `kube-audit-admin`, `kube-controller-manager`, `kube-scheduler`, `cluster-autoscaler`, `guard`, and `AllMetrics` to Log Analytics.

## Naming & Tagging Standard

All resources across `dev`, `sit`, `e2e`, and `prod` follow a deterministic Azure Cloud Adoption Framework (CAF) naming convention (`<resource-prefix>-<project>-<env>-<region-short>`), except ACR which uses alphanumeric-only naming (`acr<project><env><suffix>`).

## Multi-Environment Isolation & Network Allocation

Each environment lives in its own root module directory under `terraform/environments/<env>/` with an isolated remote state key (`<env>.terraform.tfstate`) and non-overlapping VNet CIDR blocks so future hub-and-spoke peering never conflicts:

| Environment | VNet CIDR | AKS Subnet | Private Endpoints Subnet | AKS API Access | ACR SKU & Network |
| --- | --- | --- | --- | --- | --- |
| `dev` | `10.10.0.0/16` | `10.10.0.0/20` | `10.10.16.0/24` | `authorized_ip_ranges` | `Standard` (public allowed) |
| `sit` | `10.20.0.0/16` | `10.20.0.0/20` | `10.20.16.0/24` | `authorized_ip_ranges` | `Standard` (public allowed) |
| `e2e` | `10.30.0.0/16` | `10.30.0.0/20` | `10.30.16.0/24` | `authorized_ip_ranges` | `Premium`, zone-redundant |
| `prod` | `10.40.0.0/16` | `10.40.0.0/20` | `10.40.16.0/24` | Private cluster (`private_cluster_enabled = true`) | `Premium`, zone-redundant, public disabled |

Mandatory tags applied across all resources:
- `Project`: `azure-k8s-security-platform`
- `Environment`: Environment name (`dev`, `sit`, `e2e`, or `prod`)
- `ManagedBy`: `terraform`
- `Repository`: `azure-k8s-infrastructure`
- `Owner`: Team/owner identifier
- `CostCenter`: Billing allocation tag

## Remote State & Terraform Cloud Migration Path

Each environment's `providers.tf` declares `backend "azurerm" {}` (initialized in CI/CD with per-environment `-backend-config` keys and OIDC authentication) alongside a commented `cloud {}` block for optional future migration to Terraform Cloud (HCP Terraform). To transition an environment to Terraform Cloud:
1. Create an organization and workspace (e.g., `azure-k8s-infrastructure-prod`) in Terraform Cloud.
2. Configure Azure OIDC dynamic provider credentials in the Terraform Cloud workspace.
3. Replace `backend "azurerm" {}` with the uncommented `cloud {}` block in `providers.tf`.
4. Run `terraform init -migrate-state`.

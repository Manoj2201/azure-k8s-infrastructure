# Security Baseline

This document summarizes the security controls enforced directly in `azure-k8s-infrastructure` and identifies downstream controls owned by companion repositories.

## Infrastructure Security Controls (Enforced in This Repository)

| Domain | Control | Implementation |
| --- | --- | --- |
| **Identity & Access** | Passwordless Azure control-plane access | Dedicated User-Assigned Managed Identities (`control_plane` and `kubelet`) replace service principals and static secrets. |
| **Identity & Access** | Least-privilege Azure RBAC | Control plane receives `Network Contributor` scoped only to the AKS subnet (not the entire subscription/RG) and `Managed Identity Operator` scoped only to the kubelet identity. |
| **Cluster Auth** | Entra ID + Azure RBAC | `azure_active_directory_role_based_access_control` has `azure_rbac_enabled = true` and `admin_group_object_ids` required by validation. |
| **Cluster Auth** | Local Kubernetes accounts disabled | `local_account_disabled = true` disables local kubeconfig admin credentials. |
| **Workload Auth** | OIDC Issuer & Workload Identity | `oidc_issuer_enabled = true` and `workload_identity_enabled = true` allow pods to exchange projected service account tokens for Azure Entra tokens without secrets. |
| **API Server Exposure** | Restricted AKS API access | `api_server_access_profile.authorized_ip_ranges` is required when `private_cluster_enabled = false`, and `0.0.0.0/0` is rejected by Terraform validation. |
| **Network Segmentation** | Subnet & NSG isolation | Separate `aks_nodes` and `private_endpoints` subnets, each bound to an NSG ending with an explicit `DenyAllOtherInbound` rule. |
| **Network Policy** | Cilium eBPF data plane | Azure CNI Overlay configured with `network_policy = "cilium"` and `network_data_plane = "cilium"` so downstream security policies can enforce L3/L4/L7 rules. |
| **Node Security** | Hardened OS & no node public IPs | `node_os_sku = "AzureLinux"` (default) and `node_public_ip_enabled = false` on both system and workload node pools. |
| **System Isolation** | Dedicated system node pool | `only_critical_addons_enabled = true` taints the `system` pool so user workloads run on the separate `workload` pool. |
| **Container Registry** | Registry admin access disabled | `admin_enabled = false` and `anonymous_pull_enabled = false` hardcoded in `terraform/modules/acr/main.tf`. |
| **Registry Integration** | Credential-free image pulls | Kubelet User-Assigned Managed Identity is granted `AcrPull` on the ACR resource ID. |
| **Audit & Logging** | Centralized diagnostic telemetry | AKS control plane audit/API logs (`kube-apiserver`, `kube-audit`, `kube-audit-admin`, etc.), Container Insights (`oms_agent` with MSI auth), and ACR repository/login logs stream to Log Analytics. |
| **CI/CD Auth** | Passwordless Azure OIDC | GitHub Actions authenticates using `azure/login@v2` and `ARM_USE_OIDC=true` with federated credentials scoped per GitHub Environment (`dev`, `sit`, `e2e`, `prod`); zero client secrets are stored. |
| **Deployment Governance** | Environment isolation & gates | Separate state keys (`<env>.terraform.tfstate`), per-environment concurrency locks (`cancel-in-progress: false`), and GitHub Environment approval gates before `sit`/`e2e`/`prod` applies. |
| **Production Hardening** | Private cluster & private ACR | `prod` defaults to `private_cluster_enabled = true`, `acr_public_network_access_enabled = false`, `acr_zone_redundancy_enabled = true`, and unlimited Log Analytics daily cap (`-1`) with 90-day retention. |
| **Secret & State Hygiene** | No committed secrets or state | `.gitignore` excludes `*.tfstate*`, `.terraform/`, `*.tfvars`, and secret files; `terraform.tfvars.example` contains placeholders only. |

## Controls Owned by Companion Repositories

To prevent ownership conflicts and drift between Terraform and Kubernetes controllers:

- **`azure-k8s-security-platform`** owns:
  - Admission control policies (e.g., Kyverno / OPA Gatekeeper constraints)
  - Runtime threat detection rules and eBPF/Falco configurations
  - Kubernetes `NetworkPolicy` / `CiliumNetworkPolicy` baselines
  - Security dashboards, KQL detection queries, and alert rules on top of the Log Analytics workspace
- **`azure-k8s-gitops`** owns:
  - Argo CD bootstrap and App-of-Apps definitions
  - Helm releases and workload manifests
  - Federated Identity Credentials / Kubernetes ServiceAccount annotations for application workloads

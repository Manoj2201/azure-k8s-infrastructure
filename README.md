# azure-k8s-infrastructure

Azure Infrastructure as Code (IaC) repository for the **Azure Kubernetes Security & Threat Protection Platform**.

This repository exclusively provisions and manages foundational Azure cloud infrastructure using **Terraform 1.9+** and the **AzureRM 4.x** provider across four isolated environments (`dev`, `sit`, `e2e`, `prod`).

## Repository Responsibilities & Separation of Duties

| Repository | Scope |
| --- | --- |
| **`azure-k8s-infrastructure`** (this repo) | Azure Resource Group, Virtual Network, Subnets, NSGs, Log Analytics Workspace, Azure Container Registry, Managed Identities, Role Assignments, and AKS Cluster & Node Pools. |
| **`azure-k8s-security-platform`** | Kubernetes security policies, runtime threat detection, and security monitoring configurations. |
| **`azure-k8s-gitops`** | Argo CD, Helm charts, and workload application deployment configurations. |

> **Boundary Rule:** Kubernetes resources (namespaces, Helm releases, manifests, Argo CD applications, and policy objects) are never managed in Terraform here to avoid ownership conflicts with Argo CD and security-platform automation.

## Repository Structure

```text
azure-k8s-infrastructure/
├── terraform/
│   ├── modules/
│   │   ├── networking/          # VNet, AKS/PE subnets, NSGs
│   │   ├── monitoring/          # Log Analytics workspace
│   │   ├── acr/                 # Azure Container Registry (admin disabled) + diagnostics
│   │   └── aks/                 # AKS cluster, system/workload pools, UAIs, RBAC, OIDC, diagnostics
│   └── environments/
│       ├── dev/                 # Development environment (10.10.0.0/16)
│       ├── sit/                 # System Integration Testing environment (10.20.0.0/16)
│       ├── e2e/                 # End-to-End pre-prod environment (10.30.0.0/16)
│       └── prod/                # Production private-cluster environment (10.40.0.0/16)
├── .github/
│   └── workflows/
│       ├── terraform-validate.yml # PR/push format & syntax validation (no cloud creds)
│       ├── terraform-deploy.yml   # OIDC manual plan/apply pipeline per environment
│       ├── terraform-destroy.yml  # Guarded OIDC plan-destroy/destroy pipeline
│       └── _terraform-env.yml     # Reusable OIDC plan/apply/destroy pipeline per environment
├── documentation/
│   ├── architecture.md
│   ├── prerequisites.md
│   └── security-baseline.md
├── .gitignore
└── README.md
```

## Environment Matrix

| Environment | VNet CIDR | AKS API Exposure | AKS Tier | ACR SKU | Log Retention / Cap |
| --- | --- | --- | --- | --- | --- |
| **`dev`** | `10.10.0.0/16` | Restricted `authorized_ip_ranges` | `Free` | `Standard` | 30 days / 5 GB/day |
| **`sit`** | `10.20.0.0/16` | Restricted `authorized_ip_ranges` | `Standard` | `Standard` | 30 days / 10 GB/day |
| **`e2e`** | `10.30.0.0/16` | Restricted `authorized_ip_ranges` | `Standard` | `Premium` (zone-redundant) | 60 days / 20 GB/day |
| **`prod`** | `10.40.0.0/16` | Private cluster (`private_cluster_enabled = true`) | `Standard` | `Premium` (private, zone-redundant) | 90 days / Unlimited |

## CI/CD & Passwordless Azure OIDC

- **Pull Requests (`terraform-validate.yml`):** Runs `terraform fmt -check`, `terraform init -backend=false`, and `terraform validate` across all modules and environments without requiring Azure credentials.
- **Deployments (`terraform-deploy.yml` + `_terraform-env.yml`):** Uses GitHub Actions **OpenID Connect (OIDC)** via `azure/login@v2` and `ARM_USE_OIDC=true`—with **zero hardcoded or long-lived client secrets**. Each environment maps to an isolated GitHub Environment (`dev`, `sit`, `e2e`, `prod`), separate Azure Storage state key (`<env>.terraform.tfstate`), and concurrency lock (`terraform-<env>`).
- **Teardown (`terraform-destroy.yml` + `_terraform-env.yml`):** Manual-only (`workflow_dispatch`) guarded destroy pipeline supporting `plan-destroy` and `destroy`, requiring exact typed `confirm_environment` confirmation plus GitHub Environment protection approvals.

## Local Validation

```bash
# Format check
terraform fmt -check -recursive -diff terraform/

# Validate any environment without remote state
cd terraform/environments/dev
terraform init -backend=false
terraform validate
```

## Documentation

- [Architecture & Dependency Graph](documentation/architecture.md)
- [Prerequisites, OIDC & Setup](documentation/prerequisites.md)
- [Security Baseline](documentation/security-baseline.md)

# Prerequisites & Setup Guide

## Required Local Tooling

| Tool | Minimum Version | Purpose |
| --- | --- | --- |
| Terraform | `>= 1.9.0` | Infrastructure provisioning and syntax validation |
| Azure CLI (`az`) | `>= 2.60.0` | Authenticating to Azure and inspecting Entra ID / subscription metadata |
| Git | `>= 2.40.0` | Version control |

## Azure Subscription & Entra ID Prerequisites

Before running `terraform plan` or `terraform apply` (in an authorized deployment phase):

1. **Azure Subscription & Permissions**
   - You need an active Azure subscription with permissions to create Resource Groups, VNets, ACR, Log Analytics Workspaces, Managed Identities, AKS clusters, and RBAC `Role Assignments` (typically `Contributor` + `User Access Administrator`, or `Owner`).

2. **Resource Provider Registration**
   Ensure the following Azure resource providers are registered in your subscription:
   - `Microsoft.ContainerService`
   - `Microsoft.ContainerRegistry`
   - `Microsoft.Network`
   - `Microsoft.OperationalInsights`
   - `Microsoft.ManagedIdentity`
   - `Microsoft.Insights`
   - `Microsoft.PolicyInsights`

   You can verify registration status via Azure CLI:
   ```bash
   az provider show --namespace Microsoft.ContainerService --query registrationState -o tsv
   ```

3. **Microsoft Entra ID Admin Group**
   - Create a Microsoft Entra ID security group per environment (for example, `grp-azk8s-dev-cluster-admins`) and obtain its **Object ID** (`id`).
   - Add authorized platform administrators to this group.
   - Supply the Object ID in `admin_group_object_ids` inside your local `terraform.tfvars` (never commit `terraform.tfvars`).

4. **Authorized Administrative IP Ranges**
   - Obtain the public CIDR(s) of your workstation, VPN, or bastion host to populate `authorized_ip_ranges` (or enable `private_cluster_enabled = true` when using private connectivity).
   - `0.0.0.0/0` is explicitly blocked by Terraform variable validation.

## Authentication & GitHub Actions Azure OIDC Setup

- **Local Development:** Sign in with `az login` and set the target subscription via `ARM_SUBSCRIPTION_ID` (or `az account set --subscription <id>`).
- **CI/CD (GitHub Actions via OpenID Connect):** The deployment workflows (`.github/workflows/terraform-deploy.yml` and `_terraform-env.yml`) authenticate to Azure using short-lived OIDC tokens—never client secrets.

### Configuring Federated Identity Credentials per Environment

1. Create one Microsoft Entra ID App Registration (or User-Assigned Managed Identity) per environment (or per subscription boundary) and grant least-privilege deployment RBAC (`Contributor` + `User Access Administrator` on target subscription/RG, plus `Storage Blob Data Contributor` on the Terraform state container).
2. Add a **Federated Identity Credential** bound strictly to each GitHub Environment (`dev`, `sit`, `e2e`, `prod`):
   ```bash
   az ad app federated-credential create \
     --id <APP_OBJECT_ID> \
     --parameters '{
       "name": "github-env-dev",
       "issuer": "https://token.actions.githubusercontent.com",
       "subject": "repo:<GITHUB_ORG>/azure-k8s-infrastructure:environment:dev",
       "description": "GitHub Actions OIDC for dev environment",
       "audiences": ["api://AzureADTokenExchange"]
     }'
   ```
   Repeat for `:environment:sit`, `:environment:e2e`, and `:environment:prod`.
3. Create GitHub Environments named `dev`, `sit`, `e2e`, and `prod` (configure **Required reviewers** on `sit`, `e2e`, and `prod`), and set the following GitHub Environment variables (`vars`):
   - `AZURE_CLIENT_ID`
   - `AZURE_TENANT_ID`
   - `AZURE_SUBSCRIPTION_ID`
   - `TF_STATE_RESOURCE_GROUP`
   - `TF_STATE_STORAGE_ACCOUNT`
   - `TF_STATE_CONTAINER`
   - `ACR_NAME_SUFFIX`
   - `ADMIN_GROUP_OBJECT_IDS` (JSON list, e.g. `["<group-oid>"]`)
   - `AUTHORIZED_IP_RANGES` (JSON list for `dev`, `sit`, `e2e`; omit in `prod` when `private_cluster_enabled = true`)

## Local Validation Workflow

To verify formatting and configuration validity without touching Azure or creating state:

```bash
# 1. Check Terraform formatting across all modules and environments
terraform fmt -check -recursive -diff terraform/

# 2. Initialize providers without a remote backend and validate an environment
cd terraform/environments/dev
terraform init -backend=false
terraform validate
```

To prepare variables for a future `terraform plan` (never commit `terraform.tfvars`):

```bash
cp terraform.tfvars.example terraform.tfvars
```

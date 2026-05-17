# RoboShop Test — End-to-End DevOps + Data Pipeline

A learning project deploying [RoboShop](https://learndevopsonline.github.io/learndevopsonline/build/docs/RoboShop-Project-V3/project-overview/) on **Azure Kubernetes Service** with a full **CI/CD pipeline** and a **data pipeline** (ADLS Gen2 → ADF → Databricks → PowerBI).

**Domain:** `roboshop-test.skilltechnology.online`

---

## Architecture

```
GitHub Actions CI/CD
       │
       ▼
  Azure ACR (images)
       │
       ▼
  AKS Cluster (roboshop-test-aks)
  └── Namespace: roboshop-test
       ├── Frontend (Nginx)          ← roboshop-test.skilltechnology.online
       ├── Catalogue (Node.js)       ← /api/catalogue
       └── MongoDB (StatefulSet)     ← persistent data

Data Pipeline (Azure)
  ADLS Gen2 (bronze/silver/gold)
       │
  Azure Data Factory (ADF)
       │ (next phase)
  Databricks → PowerBI
```

---

## Project Structure

```
DataPipeline/
├── app/
│   ├── catalogue/          ← Node.js service (MongoDB)
│   └── frontend/           ← Nginx + static HTML
├── infra/
│   ├── aks/                ← Terraform: AKS + ACR
│   └── data/               ← Terraform: ADLS Gen2 + ADF
├── platform/               ← Terraform: nginx-ingress + cert-manager
├── gitops/
│   └── apps/
│       ├── mongodb/        ← Helm chart
│       ├── catalogue/      ← Helm chart
│       └── frontend/       ← Helm chart (with Ingress)
├── .github/workflows/
│   ├── build-catalogue.yml ← CI/CD for catalogue
│   ├── build-frontend.yml  ← CI/CD for frontend
│   └── infra-deploy.yml    ← Manual infra apply/destroy
├── bootstrap.sh            ← One-time: create TF state backend
├── build.sh                ← Deploy everything
└── destroy.sh              ← Tear down (EOD cost saving)
```

---

## Quick Start

### Prerequisites
- Azure CLI (`az login` done)
- Terraform ≥ 1.8
- kubectl + helm installed
- GitHub repo secrets set (see below)

### Step 1 — Bootstrap (run once)
```bash
bash bootstrap.sh
```
Creates the Terraform state storage account.

### Step 2 — Build
```bash
bash build.sh
```
This will:
1. Deploy AKS cluster (2× Standard_B2s) + ACR
2. Deploy ADLS Gen2 (bronze/silver/gold) + ADF
3. Install nginx-ingress + cert-manager
4. Deploy MongoDB, Catalogue, Frontend via Helm

### Step 3 — DNS
After `build.sh` outputs the Ingress IP, add an A record:
```
roboshop-test.skilltechnology.online → <INGRESS_IP>
```
Then visit: https://roboshop-test.skilltechnology.online

### Destroy (EOD)
```bash
bash destroy.sh
```

---

## GitHub Actions Secrets Required

| Secret | Description |
|--------|-------------|
| `AZURE_CLIENT_ID` | Service Principal App ID |
| `AZURE_TENANT_ID` | Azure Tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Azure Subscription ID |

> Use OIDC Federated Credentials for the service principal (no rotating secrets).

### Create the Service Principal
```bash
az ad sp create-for-rbac \
  --name "sp-roboshop-test-cicd" \
  --role Contributor \
  --scopes /subscriptions/<SUBSCRIPTION_ID> \
  --sdk-auth
```
Set the output values as GitHub repo secrets.

---

## Data Pipeline (Phase 2 — coming next)

| Layer | Tool | Purpose |
|-------|------|---------|
| Bronze | ADLS Gen2 `/bronze/orders` | Raw order events from RoboShop |
| Silver | Databricks / ADF Pipeline | Clean, deduplicate, type-cast |
| Gold | ADLS Gen2 `/gold/orders_agg` | Aggregated by date/category |
| Visualize | PowerBI | Dashboard on top of Gold layer |

The ADLS account and ADF instance are already provisioned by `infra/data/`.
Next steps: add Databricks workspace + ADF pipeline JSON.

---

## Cost Estimate (UK West)

| Resource | Cost/hr | Notes |
|----------|---------|-------|
| AKS 2× B2s | ~$0.08 | Destroy EOD |
| ACR Basic | ~$0.003 | Keep always |
| ADLS Gen2 | ~$0.001 | Keep always |
| ADF | ~$0.001 | Free tier + per activity |
| **Total running** | **~$0.09/hr** | ≈ $0.72/day if 8h |

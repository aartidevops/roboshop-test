#!/bin/bash
# build.sh — deploy AKS cluster + data stack + platform tools
# Usage: bash build.sh
set -euo pipefail

AKS_CLUSTER="roboshop-test-aks"
AKS_RG="rg-roboshop-test"

echo "═══════════════════════════════════════════════════════"
echo " RoboShop Test — Build"
echo "═══════════════════════════════════════════════════════"

# Step 1: AKS + ACR infra
echo ""
echo "▶ Step 1: Deploying AKS + ACR..."
cd infra/aks
terraform init -upgrade
terraform apply -var-file=terraform.tfvars -auto-approve
cd ../..

# Step 2: Data stack (ADLS + ADF)
echo ""
echo "▶ Step 2: Deploying Data Pipeline (ADLS + ADF)..."
cd infra/data
terraform init -upgrade
terraform apply -var-file=terraform.tfvars -auto-approve
cd ../..

# Step 3: Get AKS credentials
echo ""
echo "▶ Step 3: Getting AKS kubeconfig..."
az aks get-credentials \
  --name $AKS_CLUSTER \
  --resource-group $AKS_RG \
  --overwrite-existing

kubectl config use-context $AKS_CLUSTER
kubectl wait --for=condition=Ready nodes --all --timeout=300s

# Step 4: Platform tools (nginx-ingress + cert-manager)
echo ""
echo "▶ Step 4: Deploying platform tools..."
cd platform
terraform init -upgrade
terraform apply -auto-approve
cd ..

# Step 5: Create namespace
echo ""
echo "▶ Step 5: Creating namespace..."
kubectl apply -f gitops/namespaces/roboshop-test.yaml

# Step 6: Deploy MongoDB first (catalogue depends on it)
echo ""
echo "▶ Step 6: Deploying MongoDB..."
helm upgrade --install mongodb gitops/apps/mongodb \
  --namespace roboshop-test \
  --wait --timeout 5m

# Step 7: Deploy Catalogue
echo ""
echo "▶ Step 7: Deploying Catalogue..."
ACR_SERVER=$(cd infra/aks && terraform output -raw acr_login_server)
helm upgrade --install catalogue gitops/apps/catalogue \
  --namespace roboshop-test \
  --set image.repository="${ACR_SERVER}/catalogue" \
  --wait --timeout 5m

# Step 8: Deploy Frontend
echo ""
echo "▶ Step 8: Deploying Frontend..."
helm upgrade --install frontend gitops/apps/frontend \
  --namespace roboshop-test \
  --set image.repository="${ACR_SERVER}/frontend" \
  --wait --timeout 5m

# Step 9: Get ingress IP
echo ""
echo "▶ Step 9: Getting ingress IP..."
sleep 30  # wait for LB provisioning
INGRESS_IP=$(kubectl get svc -n ingress-nginx ingress-nginx-controller \
  -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

echo ""
echo "═══════════════════════════════════════════════════════"
echo " ✅ Build Complete!"
echo "═══════════════════════════════════════════════════════"
echo ""
echo " Ingress IP : $INGRESS_IP"
echo " DNS Record : roboshop-test.skilltechnology.online → $INGRESS_IP"
echo ""
echo " ➡ Add this A record to your DNS provider, then visit:"
echo "   https://roboshop-test.skilltechnology.online"
echo ""
echo " AKS Status:"
kubectl get nodes
echo ""
kubectl get pods -n roboshop-test

#!/bin/bash
# destroy.sh — tear down everything (run EOD to save cost)
# Usage: bash destroy.sh
set -euo pipefail

echo "═══════════════════════════════════════════════════════"
echo " RoboShop Test — Destroy (EOD cost saving)"
echo "═══════════════════════════════════════════════════════"
echo ""
read -p "⚠ This will destroy AKS + Data stack. Continue? (yes/no): " confirm
[[ "$confirm" != "yes" ]] && echo "Aborted." && exit 0

# Remove Helm releases first (avoids TF state conflicts with K8s resources)
echo ""
echo "▶ Removing Helm releases..."
helm uninstall frontend --namespace roboshop-test 2>/dev/null || true
helm uninstall catalogue --namespace roboshop-test 2>/dev/null || true
helm uninstall mongodb --namespace roboshop-test 2>/dev/null || true
helm uninstall ingress-nginx --namespace ingress-nginx 2>/dev/null || true
helm uninstall cert-manager --namespace cert-manager 2>/dev/null || true

# Destroy platform TF (namespaces etc)
echo ""
echo "▶ Destroying platform..."
cd platform
terraform destroy -auto-approve 2>/dev/null || true
cd ..

# Destroy data stack
echo ""
echo "▶ Destroying Data stack (ADLS + ADF)..."
cd infra/data
terraform destroy -var-file=terraform.tfvars -auto-approve
cd ../..

# Destroy AKS (most expensive — destroy last)
echo ""
echo "▶ Destroying AKS + ACR..."
cd infra/aks
terraform destroy -var-file=terraform.tfvars -auto-approve
cd ../..

echo ""
echo "✅ All resources destroyed."
echo "   Run 'bash bootstrap.sh && bash build.sh' to rebuild tomorrow."

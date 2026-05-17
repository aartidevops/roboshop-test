#!/bin/bash
# bootstrap.sh — one-time setup for roboshop-test project
# Run ONCE before build.sh
# Usage: bash bootstrap.sh
set -euo pipefail

SUBSCRIPTION_ID=$(az account show --query id -o tsv)
TFSTATE_RG="rg-roboshop-test-tfstate"
TFSTATE_SA="roboshoptesttfstate"   # must be globally unique!
TFSTATE_CONTAINER="tfstate"
LOCATION="ukwest"

echo "═══════════════════════════════════════════════════════"
echo " RoboShop Test — Bootstrap"
echo " Subscription: $SUBSCRIPTION_ID"
echo "═══════════════════════════════════════════════════════"

# 1. Create resource group for Terraform state
echo "▶ Creating TFState resource group..."
az group create --name $TFSTATE_RG --location $LOCATION --output none

# 2. Create storage account for Terraform state backend
echo "▶ Creating TFState storage account..."
az storage account create \
  --name $TFSTATE_SA \
  --resource-group $TFSTATE_RG \
  --location $LOCATION \
  --sku Standard_LRS \
  --output none

# 3. Create blob container
echo "▶ Creating tfstate container..."
az storage container create \
  --name $TFSTATE_CONTAINER \
  --account-name $TFSTATE_SA \
  --auth-mode login \
  --output none

echo ""
echo "✅ Bootstrap complete!"
echo "   Terraform state backend: $TFSTATE_SA/$TFSTATE_CONTAINER"
echo ""
echo "Next step: bash build.sh"

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.110"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-roboshop-test-tfstate"
    storage_account_name = "roboshoptesttfstate"
    container_name       = "tfstate"
    key                  = "data.tfstate"
  }
}

provider "azurerm" {
  features {}
}

data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

# ─── ADLS Gen2 Storage Account ─────────────────────────────────────────────────
# Medallion architecture: bronze (raw) → silver (cleaned) → gold (aggregated)
resource "azurerm_storage_account" "adls" {
  name                     = var.adls_name          # globally unique, lowercase
  resource_group_name      = data.azurerm_resource_group.main.name
  location                 = data.azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"                  # cheapest, test only
  account_kind             = "StorageV2"
  is_hns_enabled           = true                   # HNS = Hierarchical Namespace = ADLS Gen2
  tags                     = local.tags
}

# Medallion layers as containers
resource "azurerm_storage_data_lake_gen2_filesystem" "bronze" {
  name               = "bronze"
  storage_account_id = azurerm_storage_account.adls.id
}

resource "azurerm_storage_data_lake_gen2_filesystem" "silver" {
  name               = "silver"
  storage_account_id = azurerm_storage_account.adls.id
}

resource "azurerm_storage_data_lake_gen2_filesystem" "gold" {
  name               = "gold"
  storage_account_id = azurerm_storage_account.adls.id
}

# ─── Azure Data Factory ─────────────────────────────────────────────────────────
resource "azurerm_data_factory" "adf" {
  name                = var.adf_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  identity {
    type = "SystemAssigned"
  }
  tags = local.tags
}

# Give ADF identity access to ADLS (Storage Blob Data Contributor)
resource "azurerm_role_assignment" "adf_adls" {
  scope                = azurerm_storage_account.adls.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_data_factory.adf.identity[0].principal_id
}

# ─── ADF Linked Service → ADLS Gen2 ────────────────────────────────────────────
# Uses Managed Identity (no hardcoded keys)
resource "azurerm_data_factory_linked_service_data_lake_storage_gen2" "adls_link" {
  name                = "ls_adls_roboshop"
  data_factory_id     = azurerm_data_factory.adf.id
  url                 = "https://${azurerm_storage_account.adls.name}.dfs.core.windows.net"
  use_managed_identity = true
}

# ─── ADF Dataset: Bronze Raw Orders ────────────────────────────────────────────
# Represents the raw JSON landing zone for roboshop order events
resource "azurerm_data_factory_dataset_json" "bronze_orders" {
  name                = "ds_bronze_orders"
  data_factory_id     = azurerm_data_factory.adf.id
  linked_service_name = azurerm_data_factory_linked_service_data_lake_storage_gen2.adls_link.name

  azure_blob_storage_location {
    container = azurerm_storage_data_lake_gen2_filesystem.bronze.name
    path      = "orders"
    filename  = "*.json"
  }

  encoding = "UTF-8"
}

locals {
  tags = {
    project     = "roboshop-test"
    environment = "test"
    managed_by  = "terraform"
    layer       = "data-pipeline"
  }
}

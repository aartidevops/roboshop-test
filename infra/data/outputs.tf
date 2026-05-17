output "adls_account_name" {
  value = azurerm_storage_account.adls.name
}

output "adls_dfs_endpoint" {
  value = "https://${azurerm_storage_account.adls.name}.dfs.core.windows.net"
}

output "adf_name" {
  value = azurerm_data_factory.adf.name
}

output "adf_managed_identity_principal_id" {
  value = azurerm_data_factory.adf.identity[0].principal_id
}

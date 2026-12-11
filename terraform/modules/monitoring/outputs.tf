output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.this.id
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.this.name
}

output "log_analytics_workspace_guid" {
  description = "Workspace GUID (customer ID) of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.this.workspace_id
}

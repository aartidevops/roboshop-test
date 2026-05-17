variable "resource_group_name" {
  description = "Shared RG (created by aks stack)"
  type        = string
  default     = "rg-roboshop-test"
}

variable "adls_name" {
  description = "Storage account name — globally unique, 3-24 lowercase alphanumeric"
  type        = string
  default     = "roboshoptestadls01"
}

variable "adf_name" {
  description = "Azure Data Factory name"
  type        = string
  default     = "roboshop-test-adf"
}

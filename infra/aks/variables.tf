variable "env" {
  description = "Environment name"
  type        = string
  default     = "test"
}

variable "project" {
  description = "Project name"
  type        = string
  default     = "roboshop"
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "UK West"
}

variable "resource_group_name" {
  type    = string
  default = "rg-roboshop-test"
}

variable "acr_name" {
  description = "Must be globally unique, alphanumeric only"
  type        = string
  default     = "roboshoptestacr01"
}

variable "aks_cluster_name" {
  type    = string
  default = "roboshop-test-aks"
}

variable "kubernetes_version" {
  type    = string
  default = "1.31.1"
}

variable "node_size" {
  description = "VM size for node pool — B2s = 2vCPU/4GB, cheapest that runs K8s"
  type        = string
  default     = "Standard_B2s"
}

variable "node_count" {
  description = "Fixed node count (no autoscaler to keep cost predictable)"
  type        = number
  default     = 2
}

variable "kube_context" {
  description = "kubectl context name — set after az aks get-credentials"
  type        = string
  default     = "roboshop-test-aks"
}

variable "acme_email" {
  description = "Email for Let's Encrypt cert notifications"
  type        = string
  default     = "aartichaple2124@gmail.com"
}

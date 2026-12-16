variable "environment" {
  description = "Deployment environment name"
  type        = string
  default     = "dev"
}

variable "app_name" {
  description = "Application identifier"
  type        = string
  default     = "sig-verify-demo"
}

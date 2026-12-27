variable "aws_region" {
  description = "AWS region for the infrastructure."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project identifier used for resource naming."
  type        = string
  default     = "aws-terraform-lab"
}

variable "environment" {
  description = "Environment identifier."
  type        = string
  default     = "p3"
}

variable "cluster_version" {
  type    = string
  default = "1.36"
}

variable "allowed_cidrs" {
  description = "Public IPs allowed to reach the Kubernetes API."
  type        = list(string)
  validation {
    condition     = length(var.allowed_cidrs) > 0 && !contains(var.allowed_cidrs, "0.0.0.0/0")
    error_message = "Give specific IPs; do not open the API to everyone."
  }
}

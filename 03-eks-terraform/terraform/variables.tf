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



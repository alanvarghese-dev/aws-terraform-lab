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
  default     = "p1"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size_gb" {
  description = "EC2 root EBS volume size in GiB."
  type        = number
  default     = 8

  validation {
    condition     = var.root_volume_size_gb >= 8
    error_message = "The root volume must be at least 8 GiB."
  }
}

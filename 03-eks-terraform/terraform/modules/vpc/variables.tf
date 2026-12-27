variable "name" {
  type = string
}

variable "cidr_block" {
  type    = string
  default = "10.30.0.0/16"
}

variable "subnet_count" {
  type    = number
  default = 2
  validation {
    condition     = var.subnet_count >= 2
    error_message = "EKS needs subnets in at least two AZs."
  }
}

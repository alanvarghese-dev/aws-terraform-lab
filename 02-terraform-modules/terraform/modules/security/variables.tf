variable "name_prefix" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9-]{3,30}$", var.name_prefix))
    error_message = "Use 3-30 lowercase letters, digits or hyphens."
  }
}

variable "vpc_id" {
  type = string
}

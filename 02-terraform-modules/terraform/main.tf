provider "aws" {
  region = "ap-south-1"
  default_tags {
    tags = {
      Project     = "aws-terraform-lab"
      Environment = "p2"
      Phase       = "P2"
      ManagedBy   = "Terraform"
    }
  }
}
module "networking" {
  source = "./modules/networking"
}
module "security" {
  source      = "./modules/security"
  name_prefix = "aws-terraform-lab-p2"
  vpc_id      = module.networking.vpc_id
}
output "vpc_id" {
  value = module.networking.vpc_id
}

output "subnet_id" {
  value = module.networking.subnet_id
}

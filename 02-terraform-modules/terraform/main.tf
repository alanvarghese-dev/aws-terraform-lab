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
module "compute" {
  source                = "./modules/compute"
  name_prefix           = "aws-terraform-lab-p2"
  subnet_id             = module.networking.subnet_id
  security_group_id     = module.security.security_group_id
  instance_profile_name = module.security.instance_profile_name
}

output "instance_id" {
  value = module.compute.instance_id
}
output "vpc_id" {
  value = module.networking.vpc_id
}

output "subnet_id" {
  value = module.networking.subnet_id
}

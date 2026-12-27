locals {
  name = "${var.project_name}-${var.environment}"
}

module "vpc" {
  source = "./modules/vpc"
  name   = local.name
}

module "eks" {
  source          = "./modules/eks"
  name            = local.name
  cluster_version = var.cluster_version
  subnet_ids      = module.vpc.public_subnet_ids
  allowed_cidrs   = var.allowed_cidrs
}

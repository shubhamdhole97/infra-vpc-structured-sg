terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

module "prod" {
  source               = "./modules/vpc"
  name                 = "prod"
  vpc_cidr             = var.prod_vpc_cidr
  public_subnet_cidr   = var.prod_public_subnet_cidr
  private_subnet_cidr  = var.prod_private_subnet_cidr
  tags                 = var.tags
}

module "dev" {
  source               = "./modules/vpc"
  name                 = "dev"
  vpc_cidr             = var.dev_vpc_cidr
  public_subnet_cidr   = var.dev_public_subnet_cidr
  private_subnet_cidr  = var.dev_private_subnet_cidr
  tags                 = var.tags
}

# Security Groups (SSH + ICMP between VPCs)
module "prod_sg" {
  source        = "./modules/security-group"
  name          = "prod-ssh-icmp"
  vpc_id        = module.prod.vpc_id
  allowed_cidrs = [module.dev.vpc_cidr]
  tags          = var.tags
}

module "dev_sg" {
  source        = "./modules/security-group"
  name          = "dev-ssh-icmp"
  vpc_id        = module.dev.vpc_id
  allowed_cidrs = [module.prod.vpc_cidr]
  tags          = var.tags
}

module "prod_dev_peering" {
  source                   = "./modules/vpc-peering"
  name                     = "prod-to-dev-peering"
  requester_vpc_id         = module.prod.vpc_id
  accepter_vpc_id          = module.dev.vpc_id
  requester_cidr           = module.prod.vpc_cidr
  accepter_cidr            = module.dev.vpc_cidr
  requester_route_tables   = module.prod.route_tables_map
  accepter_route_tables    = module.dev.route_tables_map
  auto_accept              = true
  tags                     = var.tags
}

output "prod_vpc_id"            { value = module.prod.vpc_id }
output "dev_vpc_id"             { value = module.dev.vpc_id }
output "prod_public_subnet_id"  { value = module.prod.public_subnet_id }
output "prod_private_subnet_id" { value = module.prod.private_subnet_id }
output "dev_public_subnet_id"   { value = module.dev.public_subnet_id }
output "dev_private_subnet_id"  { value = module.dev.private_subnet_id }
output "prod_igw_id"            { value = module.prod.igw_id }
output "dev_igw_id"             { value = module.dev.igw_id }
output "prod_nat_gw_id"         { value = module.prod.nat_gw_id }
output "dev_nat_gw_id"          { value = module.dev.nat_gw_id }
output "vpc_peering_connection_id" { value = module.prod_dev_peering.peering_id }
output "prod_sg_id"             { value = module.prod_sg.id }
output "dev_sg_id"              { value = module.dev_sg.id }

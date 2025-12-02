terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "networking" {
  source = "./terraform_modules/networking"

  environment = var.networking_environment
  project_prefix = var.networking_project_prefix
  vpc_cidr = var.networking_vpc_cidr
  availability_zones = var.networking_availability_zones
  public_subnets = var.networking_public_subnets
  private_subnets = var.networking_private_subnets
  database_subnets = var.networking_database_subnets
  enable_nat_gateway = var.networking_enable_nat_gateway
  single_nat_gateway = var.networking_single_nat_gateway
  enable_vpn_gateway = var.networking_enable_vpn_gateway
  enable_flow_logs = var.networking_enable_flow_logs
  enable_s3_endpoint = var.networking_enable_s3_endpoint
}

module "efs" {
  source = "./terraform_modules/efs"

  project_prefix = var.networking_project_prefix
  vpc_id = module.networking.vpc_id
  private_subnet_ids = module.networking.private_subnet_ids
  app_sg_id = module.security_groups.app_sg_id
}

module "security_groups" {
  source = "./terraform_modules/security_groups"

  vpc_id = module.networking.vpc_id
  project_prefix = var.networking_project_prefix
  app_ingress_ports = var.security_groups_app_ingress_ports
  lb_ingress_ports = var.security_groups_lb_ingress_ports
  enable_bastion = var.security_groups_enable_bastion
  bastion_allowed_cidr = var.security_groups_bastion_allowed_cidr
}

module "acm" {
  source = "./terraform_modules/acm"

  domain_name = var.acm_domain_name
  alternative_names = var.acm_alternative_names
  project_prefix = var.networking_project_prefix
}

module "load_balancer" {
  source = "./terraform_modules/load_balancer"

  vpc_id = module.networking.vpc_id
  subnet_ids = module.networking.public_subnet_ids
  security_group_ids = [module.security_groups.lb_sg_id]
  project_prefix = var.networking_project_prefix
  app_port = var.load_balancer_app_port
  enable_https = var.load_balancer_enable_https
  certificate_arn = module.acm.certificate_arn
}

module "autoscaling" {
  source = "./terraform_modules/autoscaling"

  project_prefix = var.networking_project_prefix
  vpc_id = module.networking.vpc_id
  subnet_ids = module.networking.private_subnet_ids
  security_group_ids = [module.security_groups.app_sg_id]
  target_group_arns = module.load_balancer.target_group_arns
  efs_id = module.efs.efs_id
  ami_id = var.autoscaling_ami_id
  instance_type = var.autoscaling_instance_type
  key_name = var.autoscaling_key_name
  min_size = var.autoscaling_min_size
  max_size = var.autoscaling_max_size
  desired_capacity = var.autoscaling_desired_capacity
  target_cpu_utilization = var.autoscaling_target_cpu_utilization
}


# Bastion Host (Managed at Root Level for Simplicity)
resource "aws_instance" "bastion" {
  ami                         = "ami-0c02fb55956c7d316" # Amazon Linux 2023
  instance_type               = "t3.micro"
  subnet_id                   = module.networking.public_subnet_ids[0]
  vpc_security_group_ids      = [module.security_groups.bastion_sg_id]
  associate_public_ip_address = true
  key_name                    = var.autoscaling_key_name # Reusing key

  tags = {
    Name = "${var.networking_project_prefix}-bastion"
  }
}

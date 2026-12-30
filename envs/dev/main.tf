# Cost-optimized development environment: SPOT t3.small nodes + single-AZ RDS
module "vpc" {
  source = "../../modules/vpc"

  name                 = var.name
  cidr_block           = var.vpc_cidr
  azs                  = var.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "eks" {
  source = "../../modules/eks"

  name                = var.name
  private_subnet_ids  = module.vpc.private_subnet_ids
  capacity_type       = "SPOT"
  node_instance_types = ["t3.small"]
  desired_size        = 1
  min_size            = 1
  max_size            = 2
}

module "rds" {
  source = "../../modules/rds"

  name                      = var.name
  vpc_id                    = module.vpc.vpc_id
  private_subnet_ids        = module.vpc.private_subnet_ids
  allowed_security_group_id = module.eks.cluster_security_group_id
  instance_class            = "db.t4g.micro"
  multi_az                  = false
  backup_retention_period   = 3
  deletion_protection       = false
}

module "eks_irsa" {
  source = "../../modules/eks-irsa"

  name               = var.name
  oidc_issuer_url    = module.eks.oidc_issuer_url
  secrets_arn_prefix = "arn:aws:secretsmanager:${var.aws_region}:*:secret:rds!"
  aws_region         = var.aws_region
}

module "observability" {
  source = "../../modules/observability"

  name                   = var.name
  db_instance_identifier = module.rds.db_instance_identifier
  eks_cluster_name       = module.eks.cluster_name
  aws_region             = var.aws_region
  alert_email            = var.alert_email
}

module "ecr" {
  source = "../../modules/ecr"

  repositories = ["opsforge-api", "opsforge-worker"]
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "rds_endpoint" {
  value = module.rds.endpoint
}

output "rds_master_secret_arn" {
  value = module.rds.secret_arn
}

output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}

output "s3_endpoint_id" {
  value = module.vpc.s3_endpoint_id
}

output "ebs_csi_role_arn" {
  value = module.eks_irsa.ebs_csi_role_arn
}

output "external_secrets_role_arn" {
  value = module.eks_irsa.external_secrets_role_arn
}

output "alerts_topic_arn" {
  value = module.observability.alerts_topic_arn
}

output "cloudwatch_dashboard_name" {
  value = module.observability.dashboard_name
}

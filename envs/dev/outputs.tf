output "vpc_id" {
  value = module.vpc.vpc_id
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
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

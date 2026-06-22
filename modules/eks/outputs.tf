# ============================================================
# EKS Module — outputs.tf
# ============================================================

output "cluster_name" {
  description = "The name of the EKS cluster."
  value       = aws_eks_cluster.main.name
}

output "cluster_id" {
  description = "The ID/name of the EKS cluster."
  value       = aws_eks_cluster.main.id
}

output "cluster_endpoint" {
  description = "The API server endpoint for the EKS cluster."
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_ca_certificate" {
  description = "Base64-encoded certificate authority data for the cluster."
  value       = aws_eks_cluster.main.certificate_authority[0].data
}

output "cluster_version" {
  description = "The Kubernetes server version for the EKS cluster."
  value       = aws_eks_cluster.main.version
}

output "cluster_role_arn" {
  description = "IAM role ARN of the EKS cluster."
  value       = aws_iam_role.eks_cluster.arn
}

output "node_group_role_arn" {
  description = "IAM role ARN attached to all managed node groups."
  value       = aws_iam_role.eks_nodes.arn
}

output "node_group_role_arns" {
  description = "Map of node group names to their IAM role ARNs."
  value = {
    for k, _ in var.node_groups : k => aws_iam_role.eks_nodes.arn
  }
}

output "cluster_security_group_id" {
  description = "Security group ID attached to the EKS control plane."
  value       = aws_security_group.eks_cluster.id
}

output "node_security_group_id" {
  description = "Security group ID attached to all worker nodes."
  value       = aws_security_group.eks_nodes.id
}

output "oidc_provider_arn" {
  description = "ARN of the OIDC provider — used to create IRSA roles for add-ons."
  value       = aws_iam_openid_connect_provider.eks.arn
}

output "oidc_provider_url" {
  description = "URL of the OIDC provider (without https:// prefix)."
  value       = replace(aws_eks_cluster.main.identity[0].oidc[0].issuer, "https://", "")
}

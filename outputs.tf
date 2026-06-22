# ============================================================
# Root Outputs — surface key values for consumers and CI/CD
# ============================================================

# --- VPC Outputs ---

output "vpc_id" {
  description = "The ID of the provisioned VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets (NAT Gateways, load balancers)."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets (EKS worker nodes)."
  value       = module.vpc.private_subnet_ids
}

output "nat_gateway_public_ips" {
  description = "Elastic IP addresses associated with the NAT Gateway(s)."
  value       = module.vpc.nat_gateway_public_ips
}

# --- EKS Outputs ---

output "cluster_name" {
  description = "The name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "The API server endpoint for the EKS cluster."
  value       = module.eks.cluster_endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "The base64-encoded certificate authority data for the cluster."
  value       = module.eks.cluster_ca_certificate
  sensitive   = true
}

output "kubeconfig_command" {
  description = "AWS CLI command to update your local kubeconfig for cluster access."
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}

output "node_group_role_arns" {
  description = "ARNs of the IAM roles attached to each managed node group."
  value       = module.eks.node_group_role_arns
}

# --- Add-ons Outputs ---

output "aws_lbc_role_arn" {
  description = "IAM role ARN for the AWS Load Balancer Controller (IRSA)."
  value       = module.addons.aws_lbc_role_arn
}

output "cluster_autoscaler_role_arn" {
  description = "IAM role ARN for the Cluster Autoscaler (IRSA)."
  value       = module.addons.cluster_autoscaler_role_arn
}

output "ebs_csi_role_arn" {
  description = "IAM role ARN for the EBS CSI Driver (IRSA)."
  value       = module.addons.ebs_csi_role_arn
}

output "installed_addons" {
  description = "Summary of which add-ons were installed."
  value       = module.addons.installed_addons
}

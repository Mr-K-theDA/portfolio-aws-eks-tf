# ============================================================
# Add-ons Module — outputs.tf
# ============================================================

output "aws_lbc_role_arn" {
  description = "IAM role ARN for the AWS Load Balancer Controller."
  value       = var.enable_aws_load_balancer_controller ? aws_iam_role.aws_lbc[0].arn : null
}

output "cluster_autoscaler_role_arn" {
  description = "IAM role ARN for the Cluster Autoscaler."
  value       = var.enable_cluster_autoscaler ? aws_iam_role.cluster_autoscaler[0].arn : null
}

output "ebs_csi_role_arn" {
  description = "IAM role ARN for the EBS CSI Driver."
  value       = var.enable_aws_ebs_csi_driver ? aws_iam_role.ebs_csi[0].arn : null
}

output "installed_addons" {
  description = "Map of add-ons that were installed."
  value = {
    aws_load_balancer_controller = var.enable_aws_load_balancer_controller
    cluster_autoscaler           = var.enable_cluster_autoscaler
    metrics_server               = var.enable_metrics_server
    aws_ebs_csi_driver           = var.enable_aws_ebs_csi_driver
  }
}

# ============================================================
# Add-ons Module — variables.tf
# Deploys core Kubernetes add-ons via Helm using IRSA for IAM
# ============================================================

variable "cluster_name" {
  description = "The name of the EKS cluster."
  type        = string
}

variable "cluster_endpoint" {
  description = "The API server endpoint of the EKS cluster."
  type        = string
}

variable "cluster_ca_certificate" {
  description = "Base64-encoded certificate authority data for the cluster."
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN of the OIDC provider for IRSA."
  type        = string
}

variable "oidc_provider_url" {
  description = "URL of the OIDC provider (without https:// prefix)."
  type        = string
}

variable "aws_region" {
  description = "The AWS region."
  type        = string
}

variable "vpc_id" {
  description = "The VPC ID — used by the AWS Load Balancer Controller."
  type        = string
}

variable "enable_aws_load_balancer_controller" {
  description = "Whether to install the AWS Load Balancer Controller."
  type        = bool
  default     = true
}

variable "enable_cluster_autoscaler" {
  description = "Whether to install the Cluster Autoscaler."
  type        = bool
  default     = true
}

variable "enable_metrics_server" {
  description = "Whether to install the Kubernetes Metrics Server (required for HPA)."
  type        = bool
  default     = true
}

variable "enable_aws_ebs_csi_driver" {
  description = "Whether to install the AWS EBS CSI Driver for persistent volumes."
  type        = bool
  default     = true
}

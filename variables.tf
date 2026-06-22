# ============================================================
# General Configuration
# ============================================================

variable "aws_region" {
  description = "The AWS region in which all resources will be created."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]$", var.aws_region))
    error_message = "Must be a valid AWS region identifier (e.g., us-east-1, eu-west-2)."
  }
}

variable "project_name" {
  description = "A short identifier for this project. Used as a prefix for resource names."
  type        = string
  default     = "portfolio-eks"

  validation {
    condition     = length(var.project_name) <= 20 && can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name must be lowercase, alphanumeric with hyphens, and at most 20 characters."
  }
}

variable "environment" {
  description = "Deployment environment (dev, staging, production)."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "environment must be one of: dev, staging, production."
  }
}

variable "owner" {
  description = "The team or individual responsible for these resources (used in tags)."
  type        = string
  default     = "platform-team"
}

# ============================================================
# VPC Configuration
# ============================================================

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "A list of Availability Zones to use for subnets. Should be at least 2 for HA."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (one per AZ). Houses NAT Gateways and load balancers."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets (one per AZ). Houses EKS worker nodes."
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]
}

variable "enable_nat_gateway" {
  description = "If true, provisions a NAT Gateway to allow private subnet egress to the internet."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "If true, uses a single NAT Gateway across all AZs (lower cost, less resilient). Set to false for production."
  type        = bool
  default     = false
}

# ============================================================
# EKS Cluster Configuration
# ============================================================

variable "kubernetes_version" {
  description = "The Kubernetes version for the EKS cluster."
  type        = string
  default     = "1.29"
}

variable "node_groups" {
  description = "A map of managed node group configurations to create."
  type = map(object({
    instance_types = list(string)
    min_size       = number
    max_size       = number
    desired_size   = number
    disk_size_gb   = number
    labels         = map(string)
    taints = list(object({
      key    = string
      value  = string
      effect = string
    }))
  }))
  default = {
    general = {
      instance_types = ["m5.large"]
      min_size       = 1
      max_size       = 5
      desired_size   = 2
      disk_size_gb   = 50
      labels         = { role = "general" }
      taints         = []
    }
  }
}

variable "endpoint_private_access" {
  description = "Whether the Amazon EKS private API server endpoint is enabled."
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Whether the Amazon EKS public API server endpoint is enabled."
  type        = bool
  default     = true
}

variable "public_access_cidrs" {
  description = "List of CIDR blocks that can access the EKS public API endpoint."
  type        = list(string)
  default     = ["0.0.0.0/0"] # Restrict this in production!
}

# ============================================================
# Add-ons Configuration
# ============================================================

variable "enable_aws_load_balancer_controller" {
  description = "Install the AWS Load Balancer Controller for ALB/NLB Ingress support."
  type        = bool
  default     = true
}

variable "enable_cluster_autoscaler" {
  description = "Install the Cluster Autoscaler to automatically right-size node groups."
  type        = bool
  default     = true
}

variable "enable_metrics_server" {
  description = "Install the Metrics Server (required for kubectl top and HPA)."
  type        = bool
  default     = true
}

variable "enable_aws_ebs_csi_driver" {
  description = "Install the AWS EBS CSI Driver for dynamic PersistentVolume provisioning."
  type        = bool
  default     = true
}

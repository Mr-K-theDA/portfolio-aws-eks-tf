# ============================================================
# VPC Module — variables.tf
# ============================================================

variable "project_name" {
  description = "Project identifier used as a name prefix."
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev, staging, production)."
  type        = string
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "List of Availability Zones in which to create subnets."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets, one per AZ."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets, one per AZ."
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Whether to create a NAT Gateway for private subnet egress."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use a single NAT Gateway for all AZs. Cost-effective for dev, avoid in production."
  type        = bool
  default     = false
}

variable "extra_tags" {
  description = "Extra tags applied to all resources (e.g., EKS cluster ownership tags)."
  type        = map(string)
  default     = {}
}

variable "public_subnet_extra_tags" {
  description = "Extra tags applied to public subnets only (e.g., AWS LBC discovery tags)."
  type        = map(string)
  default     = {}
}

variable "private_subnet_extra_tags" {
  description = "Extra tags applied to private subnets only (e.g., AWS LBC discovery tags)."
  type        = map(string)
  default     = {}
}

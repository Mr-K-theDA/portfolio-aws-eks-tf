# ============================================================
# Root Module — Orchestrates the VPC and EKS child modules
# ============================================================

module "vpc" {
  source = "./modules/vpc"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway
  single_nat_gateway   = var.single_nat_gateway

  # EKS requires specific tags on subnets for the AWS Load Balancer Controller
  # and for internal/external service discovery to work correctly.
  extra_tags = {
    "kubernetes.io/cluster/${var.project_name}-${var.environment}" = "shared"
  }
  public_subnet_extra_tags = {
    "kubernetes.io/role/elb" = "1"
  }
  private_subnet_extra_tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }
}

module "eks" {
  source = "./modules/eks"

  project_name            = var.project_name
  environment             = var.environment
  kubernetes_version      = var.kubernetes_version
  vpc_id                  = module.vpc.vpc_id
  private_subnet_ids      = module.vpc.private_subnet_ids
  node_groups             = var.node_groups
  endpoint_private_access = var.endpoint_private_access
  endpoint_public_access  = var.endpoint_public_access
  public_access_cidrs     = var.public_access_cidrs
}

module "addons" {
  source = "./modules/addons"

  cluster_name           = module.eks.cluster_name
  cluster_endpoint       = module.eks.cluster_endpoint
  cluster_ca_certificate = module.eks.cluster_ca_certificate
  oidc_provider_arn      = module.eks.oidc_provider_arn
  oidc_provider_url      = module.eks.oidc_provider_url
  aws_region             = var.aws_region
  vpc_id                 = module.vpc.vpc_id

  enable_aws_load_balancer_controller = var.enable_aws_load_balancer_controller
  enable_cluster_autoscaler           = var.enable_cluster_autoscaler
  enable_metrics_server               = var.enable_metrics_server
  enable_aws_ebs_csi_driver           = var.enable_aws_ebs_csi_driver
}

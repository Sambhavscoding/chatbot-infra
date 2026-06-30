module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~>5.21.0"
  name    = var.vpc_name
  cidr    = var.vpc_cidr

  azs = [
    "ap-south-1a",
    "ap-south-1b"
  ]

  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets

  enable_nat_gateway = true
  single_nat_gateway = true

  tags = {
    "Project" = "chatbot"
  }

  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = 1
  }
}

module "eks" {
  source          = "terraform-aws-modules/eks/aws"
  version         = "~> 20.37.2"
  cluster_name    = var.cluster_name
  cluster_version = "1.33"
cluster_endpoint_public_access  = true
cluster_endpoint_private_access = true
  subnet_ids = module.vpc.private_subnets
  vpc_id     = module.vpc.vpc_id

  enable_cluster_creator_admin_permissions = true

  eks_managed_node_groups = {

    default = {

      instance_types = ["t3.small"]

      min_size     = 1
      max_size     = 2
      desired_size = 1
    }
  }
  tags = {
    Project = "chatbot"
  }
}

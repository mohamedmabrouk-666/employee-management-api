# Get default VPC
data "aws_vpc" "default" {
  default = true
}

# Get default subnets in the region
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Get GitHub IAM user
data "aws_iam_user" "github" {
  user_name = secrets.github_iam_user
}

# Create EKS cluster
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.cluster_name
  kubernetes_version = "1.35"

  vpc_id     = data.aws_vpc.default.id
  subnet_ids = data.aws_subnets.default.ids

  # AWS EKS managed cluster access
  endpoint_public_access  = true
  endpoint_private_access = true
  enable_irsa = true

  access_entries = {
    github = {
      principal_arn = data.aws_iam_user.github.arn

      policy_associations = {
        admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }

  # EKS managed node group
  eks_managed_node_groups = {
    default = {
      instance_types = ["t3.medium"]

      min_size     = 2
      max_size     = 2
      desired_size = 2
    }
  }

  tags = {
    Environment = "development"
    ManagedBy   = "Terraform"
  }
}
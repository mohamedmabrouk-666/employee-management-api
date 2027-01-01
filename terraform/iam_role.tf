
# 1. EKS Cluster IAM Role

# Allow the EKS service to assume this role.
data "aws_iam_policy_document" "eks_cluster_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

# Create the IAM role for the EKS Control Plane.
resource "aws_iam_role" "eks_cluster_role" {
  name               = "eks-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.eks_cluster_assume_role.json

  tags = {
    Name = "eks-cluster-role"
  }
}

# Adding Permission into EKS Role
resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  role       = aws_iam_role.eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}



# 2. EKS Worker Node IAM Role
# Allow EC2 instances to assume this role.
data "aws_iam_policy_document" "eks_worker_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# Create the IAM role for EKS Worker Nodes.
resource "aws_iam_role" "eks_worker_role" {
  name               = "eks-worker-node-role"
  assume_role_policy = data.aws_iam_policy_document.eks_worker_assume_role.json

  tags = {
    Name = "eks-worker-node-role"
  }
}

# Adding Permission (AmazonEKSWorkerNodePolicy) into Worker node Role
resource "aws_iam_role_policy_attachment" "worker_node_policy" {
  role       = aws_iam_role.eks_worker_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

# Adding Permission (AmazonEC2ContainerRegistryPullOnly) into Worker node Role
resource "aws_iam_role_policy_attachment" "worker_ecr_policy" {
  role       = aws_iam_role.eks_worker_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
}

# Allow the VPC CNI plugin to manage networking and IP addresses.
# Adding Permission (AmazonEKS_CNI_Policy) into Worker node Role
resource "aws_iam_role_policy_attachment" "worker_cni_policy" {
  role       = aws_iam_role.eks_worker_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}



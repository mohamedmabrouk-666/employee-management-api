
# ==========================================
# 1. Get the Default VPC and its Subnets
# ==========================================

data "aws_vpc" "default" {
  default = true
}

# Get all subnets belonging to the default VPC.
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}


# ==========================================
# 2. Security Group for EKS Control Plane
# ==========================================

resource "aws_security_group" "eks_cluster_sg" {
  name        = "${var.cluster_name}-cluster-sg"
  description = "Additional security group for EKS control plane"
  vpc_id      = data.aws_vpc.default.id

  # Allow the Worker Nodes to access the Kubernetes API.
  ingress {
    description     = "Kubernetes API from Worker Nodes"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.worker_sg.id]
  }

  # Allow outbound communication.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.cluster_name}-cluster-sg"
  }
}


# ==========================================
# 3. Security Group for Worker Nodes
# ==========================================

resource "aws_security_group" "worker_sg" {
  name        = "${var.cluster_name}-worker-sg"
  description = "Security group for EKS Worker Nodes"
  vpc_id      = data.aws_vpc.default.id

  # Allow application access through NodePort 30080.
  # This is the only public inbound port in this example.
  ingress {
    description = "Application NodePort"
    from_port   = 30080
    to_port     = 30080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow communication between Worker Nodes.
  ingress {
    description = "Communication between Worker Nodes"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  # Allow outbound communication to AWS services and registries.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.cluster_name}-worker-sg"
  }
}


# ==========================================
# 4. Create EKS Cluster and Managed Node Group
# ==========================================

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  # Use the default VPC and its subnets.
  vpc_id     = data.aws_vpc.default.id
  subnet_ids = data.aws_subnets.default.ids

  # Attach the IAM role you created for EKS.
  create_iam_role = false
  iam_role_arn    = aws_iam_role.eks_cluster_role.arn

  # Attach our additional Security Group to the EKS Control Plane.
  additional_security_group_ids = [
    aws_security_group.eks_cluster_sg.id
  ]

  # Allow the Terraform execution identity to administer the cluster.
  enable_cluster_creator_admin_permissions = true

  # Enable the public Kubernetes API endpoint.
  endpoint_public_access = true

  # For this learning setup, the API endpoint is public.
  # Restrict this to your own public IP /32 for better security.
  endpoint_public_access_cidrs = ["0.0.0.0/0"]


  # ==========================================
  # 5. EKS Add-ons
  # ==========================================

  addons = {
    # Provides networking and IP addresses for Pods.
    vpc-cni = {
      before_compute = true
    }

    # Provides Kubernetes Service networking.
    kube-proxy = {}

    # Provides DNS resolution inside the cluster.
    coredns = {}
  }


  # ==========================================
  # 6. Managed Worker Node Group
  # ==========================================

  eks_managed_node_groups = {
    employee-workers = {

      # Use your existing Worker Node IAM role.
      create_iam_role = false
      iam_role_arn    = aws_iam_role.eks_worker_role.arn

      # Attach our Worker Node Security Group.
      vpc_security_group_ids = [
        aws_security_group.worker_sg.id
      ]

      # Also attach the EKS primary cluster SG.
      # This preserves standard EKS control-plane/node communication.
      attach_cluster_primary_security_group = true

      # EC2 instance configuration.
      instance_types = ["t3.small"]
      capacity_type  = "ON_DEMAND"
      disk_size      = 20

      # Start with two Worker Nodes.
      min_size     = 1
      desired_size = 2
      max_size     = 3

      # Keep rolling node updates controlled.
      update_config = {
        max_unavailable = 1
      }
    }
  }

  # Make sure the IAM policies exist before creating EKS resources.
  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy,
    aws_iam_role_policy_attachment.worker_node_policy,
    aws_iam_role_policy_attachment.worker_ecr_policy,
    aws_iam_role_policy_attachment.worker_cni_policy
  ]

  tags = {
    Environment = "learning"
    Project     = "employee-management-api"
  }
}

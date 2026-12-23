
# AWS Provider
provider "aws" {
  region = "us-east-1"
}

# GitHub repository OIDC subject
# Replace this with your exact GitHub subject claim
locals {
  github_subject = "repo:mohamedmabrouk-666@197501149/employee-management-api@1493086894"
}

# 1. Create GitHub OIDC Provider
resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]
}

# # 2. Create GitHub Actions IAM Role
# resource "aws_iam_role" "github_actions" {
#   name = "github-actions-admin-role"

#   # Allow GitHub Actions to assume this role
#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [{
#       Effect = "Allow"
#       Principal = {
#         Federated = aws_iam_openid_connect_provider.github.arn
#         # "Federated": "arn:aws:iam::792068516092:oidc-provider/token.actions.githubusercontent.com"
#       }
#       Action = "sts:AssumeRoleWithWebIdentity"

#       # Validate GitHub token
#       Condition = {
#         StringEquals = {
#           "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
#     #   "token.actions.githubusercontent.com:sub" = "local.github_subject:ref:refs/heads/main"
#           "token.actions.githubusercontent.com:sub" = local.github_subject
#         }
#       }
#     }]
#   })
# }



# 2. Create GitHub Actions IAM Role

resource "aws_iam_role" "github_actions" {
  name = "github-actions-admin-role"

  # Allow GitHub Actions to assume this role
  assume_role_policy = jsonencode({

  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::${var.AWS_ACCOUNT_NUM}:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "${var.GitHub_Subject_Claim}"
        }
      }
    }
  ]
})
}




# Give GitHub Actions full AWS administrator access
resource "aws_iam_role_policy_attachment" "github_admin" {
  role       = aws_iam_role.github_actions.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}


# 4. Create S3 Bucket for Terraform State
resource "aws_s3_bucket" "terraform_state" {
  bucket = "app-server-to-store-terraform-states"
   force_destroy = true
}

# Enable bucket versioning
resource "aws_s3_bucket_versioning" "state_versioning" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Enable encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "state_encryption" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block public access
resource "aws_s3_bucket_public_access_block" "state_public_access" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Output GitHub Role ARN
output "github_role_arn" {
  value = aws_iam_role.github_actions.arn
}


# Outputs related to my Register
output "ecr_repository_url" {
    description = "ECR repository URL"
    value       = aws_ecr_repository.My_ECR.repository_url
}

output "ecr_repository_arn" {
    description = "ECR repository ARN"
    value = aws_ecr_repository.My_ECR.arn
}
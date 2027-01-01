output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS Kubernetes API endpoint"
  value       = module.eks.cluster_endpoint
}

output "worker_security_group_id" {
  description = "Worker Node Security Group ID"
  value       = aws_security_group.worker_sg.id
}

output "configure_kubectl" {
  description = "Command to connect kubectl to EKS"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}
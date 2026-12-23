# Get the public IP address of the EC2 instance.
output "ec2_1_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.app_server.public_ip
}

# Get the EC2 instance ID.
output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.app_server.id
}
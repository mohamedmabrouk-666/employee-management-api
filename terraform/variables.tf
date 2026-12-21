variable "ec2_private_key" {
  description = "SSH private key content for connecting to EC2"
  type        = string
  sensitive   = true # Hides the key from Terraform logs
}
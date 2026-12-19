# 1. Create the Security Group in your default VPC
resource "aws_security_group" "app_sg" {
  name        = "employee-api-sg"
  description = "Allow HTTP and SSH traffic"

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPs"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_s3_bucket" "tf_state" {
  bucket = "app-server-to-store-terraform-states"

  lifecycle {
    prevent_destroy = true
  }
}

# 2. EC2 Instance (using default subnet)
resource "aws_instance" "app_server" {
  ami                         = "ami-0705384c0b33c194c" # Ubuntu AMI in eu-north-1
  instance_type               = "t3.micro"
  vpc_security_group_ids      = [aws_security_group.app_sg.id]
  associate_public_ip_address = true
  user_data_replace_on_change = true

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y docker.io
    systemctl start docker
    systemctl enable docker
    docker run -d -p 80:5000 --restart always ${var.docker_image}
  EOF

  tags = {
    Name = "app_server_1"
  }
}


# ===============================

# Anther EC2 Instance 
resource "aws_instance" "app_server_2" {
  ami                         = "ami-0705384c0b33c194c" # Ubuntu AMI in eu-north-1
  instance_type               = "t3.micro"
  vpc_security_group_ids      = [aws_security_group.app_sg.id]
  associate_public_ip_address = true
  user_data_replace_on_change = true

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y docker.io
    systemctl start docker
    systemctl enable docker
    docker run -d -p 80:5000 --restart always ${var.docker_image}
  EOF

  tags = {
    Name = "app_server_2"
  }
}

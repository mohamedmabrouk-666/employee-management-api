
resource "aws_instance" "app_server" {
  ami                         = "ami-040bf97b1644734d8" # Example Ubuntu AMI in eu-north-1 (verify yours)
  instance_type               = "t3.micro"  
  vpc_security_group_ids      = [aws_security_group.app_sg.id]
  subnet_id                   = aws_subnet.public.id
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
    Name = "employee-management-api"
  }
}

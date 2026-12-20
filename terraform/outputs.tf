output "ec2_1_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "ec2_2_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.app_server_2.public_ip
}

output "instance_ids" {
  value = "${aws_instance.app_server.id},${aws_instance.app_server_2.id}"
}

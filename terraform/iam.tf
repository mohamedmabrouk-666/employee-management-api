resource "aws_iam_role" "ec2_ssm_role" {
    name = "employee-api-ec2-ssm-role"

    assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
    Action = "sts:AssumeRole"
    Effect = "Allow"
    Principal = {
        Service = "https://amazonaws.com"
    }
    }]
})
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
    role       = aws_iam_role.ec2_ssm_role.name
    policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_profile" {
    name = "employee-api-ec2-profile"
    role = aws_iam_role.ec2_ssm_role.name
}

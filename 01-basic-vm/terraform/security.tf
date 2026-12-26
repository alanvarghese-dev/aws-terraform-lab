resource "aws_security_group" "ec2" {
  name        = "${var.project_name}-${var.environment}-ec2-sg"
  description = "Outbound-only security group for the P1 EC2 instance."
  vpc_id      = data.aws_vpc.default.id

  egress {
    description = "Allow outbound connectivity for SSM and package installation."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-ec2-sg"
  }
}

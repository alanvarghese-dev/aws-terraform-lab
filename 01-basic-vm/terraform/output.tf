output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.this.id
}

output "instance_type" {
  description = "EC2 instance type."
  value       = aws_instance.this.instance_type
}

output "private_ip" {
  description = "Private IP address of the EC2 instance."
  value       = aws_instance.this.private_ip
}

output "public_ip" {
  description = "Public IP address of the EC2 instance."
  value       = aws_instance.this.public_ip
}

output "vpc_id" {
  description = "Existing default VPC ID."
  value       = data.aws_vpc.default.id
}

output "subnet_id" {
  description = "Selected default subnet ID."
  value       = data.aws_subnet.selected.id
}

output "availability_zone" {
  description = "Availability zone of the selected subnet."
  value       = data.aws_subnet.selected.availability_zone
}

output "ssm_connection_command" {
  description = "Command to start an SSM session."
  value       = "aws ssm start-session --target ${aws_instance.this.id} --region ${var.aws_region}"
}

output "ansible_s3_bucket_name" {
  description = "S3 bucket used for Ansible SSM file transfers."
  value       = aws_s3_bucket.ansible_transfer.bucket
}

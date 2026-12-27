output "security_group_id" {
  value = aws_security_group.ec2.id
}

output "instance_profile_name" {
  value      = aws_iam_instance_profile.ec2_ssm.name
  depends_on = [aws_iam_role_policy_attachment.ssm_core]
}

output "vpc_id" {
  value = data.aws_vpc.default.id
}

output "subnet_id" {
  value = sort(data.aws_subnets.default.ids)[0]
}

output "vpc_id" {
  description = "The ID of the VPC"
  value = aws_vpc.tenant_vpc.id
}
output "public_subnet_ids" {
  description = "The IDs of the public subnets"
  value = [for subnet in aws_subnet.tenant_public_subnet : subnet.id]
}
output "private_subnet_ids" {
  description = "The IDs of the private subnets"
  value = [for subnet in aws_subnet.tenant_private_subnet : subnet.id]
}
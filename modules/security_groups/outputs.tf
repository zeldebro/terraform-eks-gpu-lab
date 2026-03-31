# modules/security_groups/outputs.tf
output "sg_id" {
  value = aws_security_group.this.id
}

output "public_ip" {
  value = aws_eip.api.public_ip
}

output "log_group" {
  value = aws_cloudwatch_log_group.api.name
}

output "github_deploy_role_arn" {
  value = aws_iam_role.github_deploy.arn
}

output "security_group_id" {
  value = aws_security_group.api.id
}

output "db_endpoint" {
  value = aws_db_instance.db.address
}

output "cognito_user_pool_id"     { value = module.auth.user_pool_id }
output "cognito_client_id"        { value = module.auth.client_id }
output "cognito_hosted_domain"    { value = module.auth.hosted_domain }
output "google_redirect_uri"      { value = module.auth.google_redirect_uri }
output "public_ip" {
  value = module.api.public_ip
}

output "github_deploy_role_arn" {
  value = module.api.github_deploy_role_arn
}

output "security_group_id" {
  value = module.api.security_group_id
}

output "db_endpoint" {
  value = module.api.db_endpoint
}
resource "aws_cognito_user_pool" "main" {
  name = "flash-card-${var.env}"

  # Feature plan. Check that your provider version supports this argument.
  user_pool_tier = "ESSENTIALS"

  # Users sign in with their email address.
  # These settings can't be changed later without replacing the pool.
  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  deletion_protection = var.env == "prod" ? "ACTIVE" : "INACTIVE"

  password_policy {
    minimum_length    = 10
    require_lowercase = true
    require_uppercase = true
    require_numbers   = true
    require_symbols   = false
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }
}

resource "aws_cognito_user_pool_domain" "main" {
  # Prefix must be unique in the region and can't contain "aws", "amazon", or "cognito".
  domain       = "flash-card-${var.env}-${data.aws_caller_identity.current.account_id}"
  user_pool_id = aws_cognito_user_pool.main.id
}


resource "aws_cognito_identity_provider" "google" {
  user_pool_id  = aws_cognito_user_pool.main.id
  provider_name = "Google"
  provider_type = "Google"

  provider_details = {
    client_id        = var.google_client_id
    client_secret    = var.google_client_secret
    authorize_scopes = "openid email profile"
  }

  attribute_mapping = {
    email    = "email"
    username = "sub"
    name     = "name"
  }
}

resource "aws_cognito_user_pool_client" "mobile" {
  name         = "flash-card-${var.env}-mobile"
  user_pool_id = aws_cognito_user_pool.main.id

  # A mobile app can't keep a secret, so it uses the code flow with PKCE and no client secret.
  generate_secret = false

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["openid", "email", "profile"]

  callback_urls = var.callback_urls
  logout_urls   = var.logout_urls

  supported_identity_providers = ["COGNITO", aws_cognito_identity_provider.google.provider_name]

  explicit_auth_flows = ["ALLOW_USER_SRP_AUTH", "ALLOW_REFRESH_TOKEN_AUTH"]

  prevent_user_existence_errors = "ENABLED"
  enable_token_revocation       = true

  access_token_validity  = 60
  id_token_validity      = 60
  refresh_token_validity = 30

  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }
}
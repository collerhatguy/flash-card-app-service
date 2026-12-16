variable "env" {
  type        = string
  description = "Environment name (dev, test, or prod)."
}

variable "google_client_id" {
  type        = string
  description = "OAuth client ID from Google Cloud Console. Not a secret."
}

variable "google_client_secret" {
  type        = string
  sensitive   = true
  description = "OAuth client secret from Google Cloud Console."
}

variable "callback_urls" {
  type        = list(string)
  description = "Redirect URLs the app uses after sign-in, e.g. [\"flashcards-dev://\"]. Must match the app's Amplify config exactly."
}

variable "logout_urls" {
  type        = list(string)
  description = "Redirect URLs the app uses after sign-out."
}
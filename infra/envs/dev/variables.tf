
variable "ssh_cidr" {
  type        = string
  description = "CIDR allowed to SSH in, e.g. 203.0.113.25/32"
}

variable "deploy_public_key" {
  type        = string
  default     = ""
  description = "Public half of the GitHub Actions deploy key"
}

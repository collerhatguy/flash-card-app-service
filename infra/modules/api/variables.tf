variable "env" {
  type = string
  validation {
    condition     = contains(["dev", "test", "prod"], var.env)
    error_message = "env must be dev, test, or prod."
  }
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "ssh_cidr" {
  type        = string
  description = "CIDR allowed to SSH in, e.g. 203.0.113.25/32"
}

variable "log_retention" {
  type    = number
  default = 30
}

variable "key_name" {
  type        = string
  description = "Name of an existing EC2 key pair, so you can SSH in with your .pem"
}

variable "deploy_public_key" {
  type        = string
  default     = ""
  description = "Public half of the GitHub Actions deploy key"
}

variable "github_oidc_subjects" {
  type        = list(string)
  description = "Allowed GitHub OIDC 'sub' claims for the deploy role"
}

variable "db_engine_version" {
  type = string
}

variable "db_instance_class" {
  type    = string
  default = "db.t4g.micro"
}

variable "db_multi_az" {
  type    = bool
  default = false
}

variable "db_backup_retention" {
  type    = number
  default = 1
}
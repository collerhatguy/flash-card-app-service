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
  type        = string
  description = "Postgres version for RDS. A major-only value like \"17\" lets RDS pick the latest minor release at creation time. Match the postgres image you use locally."

  validation {
    condition     = can(regex("^[0-9]+(\\.[0-9]+)?$", var.db_engine_version))
    error_message = "db_engine_version must look like \"17\" or \"17.12\"."
  }
}

variable "db_instance_class" {
  type        = string
  default     = "db.t4g.micro"
  description = "RDS instance size, which sets vCPU, memory, and hourly cost. Keep it small in dev and size up for prod based on load."

  validation {
    condition     = startswith(var.db_instance_class, "db.")
    error_message = "db_instance_class must be an RDS class such as db.t4g.micro."
  }
}

variable "db_multi_az" {
  type        = bool
  default     = false
  description = "Run a standby copy in a second availability zone with automatic failover. It roughly doubles instance cost, so it is usually off in dev and on in prod."
}

variable "db_backup_retention" {
  type        = number
  default     = 1
  description = "Days to keep automated backups, which also sets how far back point-in-time restore can go. 0 disables backups entirely."

  validation {
    condition     = var.db_backup_retention >= 0 && var.db_backup_retention <= 35
    error_message = "db_backup_retention must be between 0 and 35 days."
  }
}

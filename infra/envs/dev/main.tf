terraform {
  backend "s3" {
    bucket       = "tf-state-276761939766-us-east-2-an"
    key          = "flashcards/dev/terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true
  }
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "us-east-2"
}

module "api" {
  source            = "../../modules/api"
  env               = "dev"
  ssh_cidr          = var.ssh_cidr
  key_name          = "Illinois Jacob Laptop"
  deploy_public_key = var.deploy_public_key
  github_oidc_subjects = [
    "repo:collerhatguy@67057792/flash-card-app-service@1486318917:ref:refs/heads/main"
  ]
  db_engine_version = "17"
}

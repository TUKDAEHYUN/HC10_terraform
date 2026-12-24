terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = var.aws_region
  # cat ~/.aws/config
  shared_config_files = ["~/.aws/config"]
  # cat ~/.aws/credentials
  shared_credentials_files = ["~/.aws/credentials"]
  # aws configure list-profiles
  profile = "default"
}
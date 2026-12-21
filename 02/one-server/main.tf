terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "us-east-2"
}

resource "aws_instance" "example" {
  ami           = "ami-0f96abf95aafa8434"
  instance_type = "t3.micro"

  tags = {
    Name = "HelloWorld"
  }
}

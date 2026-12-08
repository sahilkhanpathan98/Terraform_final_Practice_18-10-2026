terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Practice example: uses the account's default VPC networking.
# For accounts without a default VPC, explicitly configure subnet_id
# and security_group_ids for a dedicated, reviewed network.
resource "aws_instance" "jenkins_created_ec2" {
  ami                    = var.ami_id
  instance_type           = var.instance_type
  associate_public_ip_address = true

  tags = {
    Name        = var.instance_name
    Provisioned = "Jenkins-Terraform"
    Environment = var.environment
  }
}

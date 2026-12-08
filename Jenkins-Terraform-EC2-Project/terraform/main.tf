
provider "aws" {
  region = var.aws_region
}

resource "aws_instance" "jenkins_demo" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name        = var.instance_name
    Environment = var.environment
  }
}

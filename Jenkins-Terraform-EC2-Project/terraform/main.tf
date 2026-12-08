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

output "instance_id" {
  description = "ID of the EC2 instance created by this configuration"
  value       = aws_instance.jenkins_demo.id
}

output "public_ip" {
  description = "Public IPv4 address, if assigned"
  value       = aws_instance.jenkins_demo.public_ip
}

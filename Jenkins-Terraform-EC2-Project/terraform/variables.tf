variable "aws_region" {
  description = "AWS region where the AMI and EC2 will be created"
  type        = string
}

variable "ami_id" {
  description = "Valid Amazon Linux AMI ID for aws_region"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "jenkins-terraform-demo"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "practice"
}

variable "aws_region" {
  description = "AWS region where the AMI and EC2 will be created"
  type        = string
  default     = "ap-southeast-2"
}

variable "ami_id" {
  description = "Amazon Linux 2023 AMI ID in the selected region"
  type        = string
  default     = "ami-0447ae07d2969fb2e"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "Jenkins Work"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "practice"
}

variable "aws_region" { type = string, default = "ap-south-1" }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "ami_id" { description = "Amazon Linux 2023 AMI for your region", type = string }
variable "key_name" { type = string }
variable "private_key_path" { description = "Local SSH private key path", type = string }
variable "ssh_username" { type = string, default = "ec2-user" }
variable "my_ip_cidr" {
  type = string
  description = "Your trusted public IPv4 CIDR, e.g. 203.0.113.5/32"
  validation {
    condition = can(cidrhost(var.my_ip_cidr, 0))
    error_message = "Provide a valid CIDR, such as your.public.ip/32."
  }
}
variable "run_every_apply" {
  description = "true uses timestamp trigger to rerun on each apply; false uses script hash"
  type = bool
  default = false
}

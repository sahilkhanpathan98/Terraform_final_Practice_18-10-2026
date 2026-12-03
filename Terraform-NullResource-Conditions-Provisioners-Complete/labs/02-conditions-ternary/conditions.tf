variable "environment" {
  type    = string
  default = "dev"
}
locals {
  instance_type = var.environment == "prod" ? "t3.small" : "t3.micro"
}
output "selected_instance_type" {
  value = local.instance_type
}

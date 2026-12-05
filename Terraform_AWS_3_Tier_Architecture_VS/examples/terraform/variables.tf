variable "api_domain" {
  description = "API DNS name configured with DNS and TLS"
  type        = string
  default     = "api.example.com"
}
variable "db_port" {
  description = "MySQL example port"
  type        = number
  default     = 3306
}

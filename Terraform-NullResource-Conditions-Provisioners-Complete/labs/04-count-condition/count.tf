variable "create_helper" {
  type    = bool
  default = true
}
resource "null_resource" "conditional" {
  count = var.create_helper ? 1 : 0
  provisioner "local-exec" {
    command = "echo conditional helper exists"
  }
}

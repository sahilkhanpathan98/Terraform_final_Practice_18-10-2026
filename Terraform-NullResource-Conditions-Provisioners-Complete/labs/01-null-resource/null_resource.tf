resource "null_resource" "demo" {
  triggers = {
    file_hash = filemd5("${path.module}/example.txt")
  }
  provisioner "local-exec" {
    command = "echo null_resource created or replaced"
  }
}

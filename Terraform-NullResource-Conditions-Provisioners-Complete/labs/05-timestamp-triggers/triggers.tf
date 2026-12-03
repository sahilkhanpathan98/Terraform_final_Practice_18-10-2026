resource "null_resource" "timestamp_demo" {
  triggers = { run_marker = timestamp() }
  provisioner "local-exec" {
    command = "echo timestamp-triggered helper lifecycle"
  }
}

output "runner_public_ip" {
  value       = aws_instance.runner.public_ip
  description = "SSH destination for the runner"
}
output "runner_instance_id" { value = aws_instance.runner.id }

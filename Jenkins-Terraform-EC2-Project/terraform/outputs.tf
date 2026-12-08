
output "instance_id" {
  description = "Created EC2 instance ID"
  value       = aws_instance.jenkins_demo.id
}

output "public_ip" {
  description = "Public IP address of created EC2"
  value       = aws_instance.jenkins_demo.public_ip
}

output "public_dns" {
  description = "Public DNS of created EC2"
  value       = aws_instance.jenkins_demo.public_dns
}

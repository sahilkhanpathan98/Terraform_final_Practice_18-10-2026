output "instance_id" {
  description = "Created EC2 instance ID"
  value       = aws_instance.jenkins_created_ec2.id
}

output "instance_public_ip" {
  description = "Public IP assigned to the EC2 instance"
  value       = aws_instance.jenkins_created_ec2.public_ip
}

output "instance_public_dns" {
  description = "Public DNS assigned to the EC2 instance"
  value       = aws_instance.jenkins_created_ec2.public_dns
}

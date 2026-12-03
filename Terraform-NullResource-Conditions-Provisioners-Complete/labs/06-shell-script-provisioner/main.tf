terraform {
  required_version = ">= 1.4.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.84" }
    null = { source = "hashicorp/null", version = "~> 3.2" }
  }
}
provider "aws" { region = var.aws_region }

resource "aws_security_group" "runner" {
  name   = "tf-provisioner-shell-runner"
  vpc_id = var.vpc_id
  ingress {
    description = "SSH from trusted workstation only"
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "tf-provisioner-shell-runner" }
}

resource "aws_instance" "runner" {
  ami                         = var.ami_id
  instance_type                = "t3.micro"
  subnet_id                   = var.subnet_id
  vpc_security_group_ids       = [aws_security_group.runner.id]
  key_name                    = var.key_name
  associate_public_ip_address  = true
  tags = { Name = "tf-shell-script-runner" }
}

resource "null_resource" "deploy_script" {
  triggers = var.run_every_apply ? {
    run_marker = timestamp()
  } : {
    script_hash = filemd5("${path.module}/scripts/setup.sh")
    instance_id = aws_instance.runner.id
  }

  depends_on = [aws_instance.runner]

  connection {
    type        = "ssh"
    host        = aws_instance.runner.public_ip
    user        = var.ssh_username
    private_key = file(var.private_key_path)
    timeout     = "5m"
  }

  # 1. Local workstation -> remote EC2
  provisioner "file" {
    source      = "${path.module}/scripts/setup.sh"
    destination = "/tmp/setup.sh"
  }

  # 2. Run the uploaded script on EC2
  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/setup.sh",
      "sudo bash /tmp/setup.sh"
    ]
  }

  # 3. Runs locally after preceding provisioners return successfully
  provisioner "local-exec" {
    command = "echo Remote setup command returned success"
  }
}

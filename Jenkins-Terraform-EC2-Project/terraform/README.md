# Terraform module for EC2

This configuration provisions a single EC2 instance using the AWS provider.

Before running:
- Choose a region enabled for your AWS account.
- Supply an AMI ID that exists in that region.
- Confirm your account has a default VPC, or customize networking.
- Ensure Jenkins' execution identity has least-privilege permissions.

Commands for local validation (not required if Jenkins is running them):
```bash
terraform init
terraform fmt
terraform validate
terraform plan
```

Never commit `terraform.tfvars`, credentials, state files, or saved plan files.

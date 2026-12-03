# 🧪 LAB 06 — Upload a Local Shell Script and Run It on EC2 with Terraform

> **Goal:** Understand exactly how Terraform creates an EC2 runner, transfers a local `setup.sh` file to it, executes that script remotely using provisioners, and reports the command result.

## 🎯 What we are building

We are **not** using Terraform to run the shell script on the Windows laptop. Terraform uses SSH to connect to Linux EC2, copies the file, and asks EC2 to execute it.

```mermaid
flowchart TD
    A[💻 Windows / VS Code] -->|terraform apply| B[Terraform CLI]
    B --> C[AWS Provider creates EC2 + SG]
    B --> D[null_resource deploy_script]
    D --> E{Trigger changed / resource created?}
    E -->|Yes| F[SSH connection]
    F --> G[file provisioner uploads setup.sh]
    G --> H[Remote path: /tmp/setup.sh]
    H --> I[remote-exec on EC2]
    I --> J[chmod +x]
    J --> K[sudo bash /tmp/setup.sh]
    K --> L[Script commands run on EC2]
    L --> M[Marker file written on EC2]
    M --> N[Remote command returns exit code]
    N --> O[local-exec prints message on workstation]
```

## 🧱 Files and their responsibility

| File | Why it exists |
|---|---|
| `main.tf` | Provider, EC2 security group, EC2 instance, null resource, connection, provisioners |
| `variables.tf` | Inputs such as VPC, subnet, AMI, key, SSH username and trusted IP |
| `outputs.tf` | Prints EC2 public IP and instance ID |
| `scripts/setup.sh` | The shell commands we want executed **on EC2** |
| `terraform.tfvars.example` | Sample values; copy it to local `terraform.tfvars` and edit |
| `.gitignore` at project root | Helps keep local secret/config files out of Git |

## 🔍 Step-by-step: what Terraform actually does

### Step 1 — You run Terraform locally

From this lab directory:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

- Terraform CLI is running on your own PC.
- `init` downloads the AWS and Null providers.
- `validate` checks Terraform syntax and configuration consistency.
- `plan` previews intended infrastructure changes.
- `apply` executes the approved plan.

### Step 2 — AWS provider creates the runner security group

Terraform creates `aws_security_group.runner`.

- Inbound TCP 22 (SSH) is allowed only from `my_ip_cidr`, which should be your public IP with `/32`.
- Outbound is open in this lab so the EC2 can reach package repositories and other destinations. Tighten this for production.
- This security group is attached to the runner EC2.

**Why SSH?** Terraform's `file` and `remote-exec` provisioners use an SSH connection to communicate with Linux EC2.

### Step 3 — AWS provider launches EC2

Terraform creates `aws_instance.runner` using:
- Existing VPC ID and subnet ID
- A valid regional Linux AMI (the example expects Amazon Linux 2023)
- Existing EC2 key-pair name
- The runner security group
- A public IP, so your workstation can SSH to it in this simple lab

The subnet must have suitable routing and the instance must be reachable from your workstation. A public IP alone does not guarantee connectivity: route table, internet gateway, network ACL and security group must all permit it.

### Step 4 — Terraform evaluates `null_resource.deploy_script`

`null_resource` is not an AWS machine and does not create infrastructure. It is a helper lifecycle object from the `hashicorp/null` provider, used here to attach provisioner actions.

Its trigger expression has two modes:

```hcl
triggers = var.run_every_apply ? {
  run_marker = timestamp()
} : {
  script_hash = filemd5("${path.module}/scripts/setup.sh")
  instance_id = aws_instance.runner.id
}
```

- When `run_every_apply = false`, Terraform watches the shell file hash and EC2 instance ID. A changed script fingerprint or instance ID changes trigger values and leads to helper replacement.
- When `run_every_apply = true`, `timestamp()` changes on later evaluations, so the helper is designed to be replaced and its creation provisioners rerun on each apply. This is intentionally noisy; use only when repeat-every-apply behavior is desired.
- The `depends_on` relationship makes the helper depend on the EC2 resource. It does **not** by itself prove SSH is ready or the operating system has finished booting.

### Step 5 — Terraform establishes SSH

The `connection` block tells Terraform:
- `host`: EC2 public IP
- `user`: Linux login username, e.g. `ec2-user`
- `private_key`: read the private key file from your local workstation
- `timeout`: allow time for SSH to become reachable

The private key is not copied to EC2 by this configuration; Terraform uses it locally to authenticate.

If connection fails, check:
1. Correct key pair was selected at EC2 creation.
2. SSH username matches the AMI.
3. Your current public IP matches the `/32` in `my_ip_cidr`.
4. EC2 is running and SSH port 22 is reachable.
5. Subnet route and public IP setup are correct.

### Step 6 — `file` provisioner uploads the script

```hcl
provisioner "file" {
  source      = "${path.module}/scripts/setup.sh"
  destination = "/tmp/setup.sh"
}
```

- `source` is a path on the computer running Terraform (your PC).
- `destination` is a path on the remote EC2 filesystem.
- Terraform transfers the file over the SSH connection.
- At this point the script is **copied, not executed**.

```mermaid
flowchart LR
  A[Local scripts/setup.sh] -->|file provisioner over SSH| B[EC2 /tmp/setup.sh]
  B --> C[File exists on EC2]
  C -.->|Not run yet| D[Execution still pending]
```

### Step 7 — `remote-exec` runs commands on EC2

```hcl
provisioner "remote-exec" {
  inline = [
    "chmod +x /tmp/setup.sh",
    "sudo bash /tmp/setup.sh"
  ]
}
```

- `remote-exec` sends commands to the remote Linux host.
- `chmod +x` marks the script executable.
- `sudo bash /tmp/setup.sh` starts Bash on EC2 and runs the script.
- The commands inside `setup.sh` execute on EC2—not on the Windows laptop.
- In this example, the script prints hostname/time, optionally installs `tree` on Amazon Linux 2023, writes a marker file under `/var/tmp`, and displays that file.
- `set -euo pipefail` makes the script fail on many command errors, unset variables, or failed pipeline components, helping Terraform receive a non-zero remote command status.

### Step 8 — Remote script returns status

If the remote command exits successfully, Terraform treats that provisioner step as successful. If it fails, Terraform apply normally reports a provisioner error and the resource may be marked tainted depending on lifecycle behavior.

**Do not confuse success messages with proof:** this lab writes a marker file as a basic check. For real deployments, explicitly verify the service, endpoint, process, or database state.

### Step 9 — `local-exec` runs on your workstation

```hcl
provisioner "local-exec" {
  command = "echo Remote setup command returned success"
}
```

- `local-exec` runs on the machine where `terraform apply` is executed.
- Here it prints to your local terminal.
- Since it is ordered after `remote-exec` in the same resource, it is reached only if earlier provisioner execution succeeds.
- The echo is a notification; it does not independently validate EC2 configuration.

## 🧠 Provisioner comparison in this exact project

| Stage | Terraform block | Location | Action |
|---|---|---|---|
| Transfer | `file` | Local → remote | `setup.sh` copied to `/tmp/setup.sh` |
| Execute | `remote-exec` | EC2 | `bash /tmp/setup.sh` |
| Notify | `local-exec` | Local PC | Echo message |

## 🔁 What happens on later `terraform apply`?

### Default (`run_every_apply = false`)
- No relevant trigger changes: `null_resource` normally does not get replaced, so its creation provisioners do not run again.
- Edit `setup.sh`: file hash changes → helper replacement → upload and execution happen again.
- Runner EC2 replaced: instance ID changes → helper replacement → provisioners run again.

### Timestamp mode (`run_every_apply = true`)
- The timestamp trigger changes on reevaluation → helper replacement → script workflow reruns.
- This can cause repeated package installation and repeated script side effects.
- The script should be idempotent (safe to repeat), and you should avoid timestamp mode unless you explicitly want it.

## 🧪 Practice tasks

1. Apply with `run_every_apply = false`.
2. SSH into EC2 and inspect `/var/tmp/terraform-provisioner-lab.txt`.
3. Run `terraform apply` again without changes; observe whether helper is replaced.
4. Change one harmless echo line in `setup.sh`; run plan and observe hash-trigger replacement.
5. Set `run_every_apply = true`; run plan/apply twice and observe replacement behavior.
6. Change the script to create a directory or marker file; make the action repeat-safe.
7. Destroy the lab when finished.

## 🧯 Troubleshooting

| Error | What to inspect |
|---|---|
| SSH timeout | Public IP, route, IGW, SG port 22, NACL, workstation IP |
| Permission denied | Private key, key pair, SSH username, file permissions |
| `dnf` not found | AMI is not Amazon Linux 2023; adapt package manager |
| Package install hangs/fails | EC2 outbound internet/NAT and DNS |
| File upload error | SSH connection and destination permissions |
| Script fails | Run `bash -x /tmp/setup.sh` manually over SSH; inspect shell error |
| Provisioner repeats unexpectedly | Trigger values, timestamp mode, resource replacement |
| No rerun after script edit | Confirm the file path used by `filemd5()` matches edited script |

## 🔐 Security and production caveats

- Never set SSH ingress to `0.0.0.0/0` for this practice lab.
- Never commit private keys, Terraform state, or populated `terraform.tfvars`.
- Do not put secrets in shell command strings; they can leak through logs, process arguments, or state.
- This sample opens outbound traffic for simplicity. Restrict it for production.
- Terraform provisioners are generally a last resort. Prefer cloud-init/user-data for bootstrap, SSM for remote management, Ansible for configuration, and dedicated deployment/migration tooling for application or database changes.

# Master Guide — Terraform Conditions, Null Resource & Provisioners

## Overview
Terraform evaluates inputs and resource configuration. A `null_resource` (Null provider) offers a lifecycle hook without creating a cloud object; provisioners can transfer files or run commands.

```mermaid
flowchart TD
 A[terraform apply] --> B[Evaluate variables / validations]
 B --> C[Conditional resource decisions]
 C --> D[null_resource lifecycle]
 D --> E[file: local script → EC2]
 E --> F[remote-exec: invoke script on EC2]
 F --> G[Script performs work on EC2]
 G --> H[optional local-exec message on workstation]
```

## Null resource
- Does not create EC2/RDS itself.
- Comes from `hashicorp/null`.
- Can host provisioners.
- `triggers` are values whose changes cause helper resource replacement.
- Provisioners run on create/replacement lifecycle.
- Terraform 1.4+ has built-in `terraform_data`, a modern alternative for many lifecycle patterns.

Example:
```hcl
resource "null_resource" "script" {
  triggers = {
    script_hash = filemd5("${path.module}/script.sh")
  }
  provisioner "local-exec" {
    command = "echo helper created or replaced"
  }
}
```

## Conditions / ternary
Syntax: `condition ? true_value : false_value`

```hcl
instance_type = var.environment == "prod" ? "t3.small" : "t3.micro"
```
This selects a value; it is not a standalone `if` statement.

## Variable validation
Validation rejects unsupported inputs and stops Terraform with a helpful message:
```hcl
variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "Use dev, test, or prod."
  }
}
```
Flow:
```mermaid
flowchart TD
 A[Input variable] --> B[Evaluate validation]
 B --> C{Condition true?}
 C -->|Yes| D[Continue plan]
 C -->|No| E[Error and stop]
```
Validation checks a value; it does not select a fallback. A default is used only when no explicit value is supplied.

## Conditional count
```hcl
count = var.create_runner ? 1 : 0
```
True creates one instance; false creates zero. `count` controls quantity, not input validation.

## Triggers and timestamp
Change-only trigger:
```hcl
triggers = {
  script_hash = filemd5("${path.module}/script.sh")
}
```
Changing script contents changes its fingerprint and causes replacement.

Timestamp trigger:
```hcl
triggers = { run_marker = timestamp() }
```
`timestamp()` returns current UTC time; because it changes on later evaluations, it can cause replacement and provisioner rerun on each apply. This is deliberately repeat-every-apply behavior and can produce noisy plans. Prefer file hash or meaningful input triggers when possible.

## Provisioners
| Provisioner | Execution location | Purpose |
|---|---|---|
| `file` | Copies from Terraform machine to remote host over SSH | Upload shell script |
| `remote-exec` | Remote EC2 | Run shell commands/script |
| `local-exec` | Machine running Terraform | Local notification/action |

```mermaid
sequenceDiagram
 participant PC as Local PC / Terraform
 participant VM as EC2 Linux
 PC->>VM: SSH + file provisioner uploads setup.sh
 PC->>VM: remote-exec: bash /tmp/setup.sh
 VM->>VM: Script commands execute locally on EC2
 VM-->>PC: Exit status
 PC->>PC: local-exec echo (optional)
```

**Key distinction:** file copies the script; remote-exec invokes it; the shell commands run on EC2. Local-exec runs on your own Terraform workstation.

## End-to-end practical
1. Terraform creates EC2 runner and its restricted SSH security group.
2. `null_resource` depends on EC2.
3. `file` uploads local `scripts/setup.sh` to `/tmp/setup.sh`.
4. `remote-exec` chmods it and invokes `sudo bash /tmp/setup.sh`.
5. Script runs on EC2 and writes a marker file.
6. `local-exec` prints a workstation message if prior provisioners succeed.

## Safety / production guidance
- Restrict SSH ingress to your trusted public IP `/32`.
- Ensure EC2 can reach the internet/package repos if script installs packages.
- Avoid plaintext secrets in command arguments, logs, state, and tfvars.
- Make scripts safe to rerun (idempotent).
- SSH readiness is not the same as application readiness.
- Provisioners are a last resort; prefer cloud-init/user-data, SSM, Ansible, or proper deployment/migration systems.

## Interview recap
- null_resource: helper lifecycle, no cloud resource.
- triggers: replacement when trigger values change.
- timestamp: changing marker; can cause rerun every apply.
- ternary: choose one of two values.
- validation: reject invalid inputs.
- count ternary: conditional resource quantity.
- file: upload; remote-exec: remote command; local-exec: local command.

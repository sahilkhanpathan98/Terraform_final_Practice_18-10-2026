#!/bin/bash
set -euo pipefail

echo "Terraform provisioner script is running on EC2: $(hostname)"
echo "UTC start time: $(date -u)"

# Amazon Linux 2023 example; adapt for another distro.
if command -v dnf >/dev/null 2>&1; then
  sudo dnf -y install tree
fi

sudo tee /var/tmp/terraform-provisioner-lab.txt >/dev/null <<EOF
Script executed successfully.
Host: $(hostname)
UTC: $(date -u)
Execution location: EC2
EOF

cat /var/tmp/terraform-provisioner-lab.txt
echo "Script finished."

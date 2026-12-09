# Jenkins Controller–Agent SSH Lab

Practical documentation project for configuring Jenkins Controller-to-Agent SSH connectivity on AWS EC2.

> **Security:** Never commit SSH private keys, AWS credentials, Jenkins secrets, real host keys, or unredacted logs. Use placeholders in documentation.

See [`docs/complete-lab-guide.md`](docs/complete-lab-guide.md) for the full sequential walkthrough.

## Contents
- Architecture and Mermaid flow diagrams
- Controller and Agent requirements
- Public/private IP usage
- SSH key pair and trust files
- `known_hosts` vs `authorized_keys`
- Ownership and permissions
- Jenkins Credentials and Node configuration
- SSH launch and Remoting
- Build logs/status return flow
- Verification, troubleshooting, and GitHub-safe publishing

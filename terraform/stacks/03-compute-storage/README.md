# 03-compute-storage: Compute and storage

Status: **planned**. Nothing here is deployed; the stack folder has no `.tf` files yet, so CI skips it.

## Scope

- Launch template + Auto Scaling group (desired 0 outside study sessions) behind an Application Load Balancer toggle
- EC2 access through SSM Session Manager only: no SSH keys, no bastion
- S3 bucket with versioning, lifecycle rules and a bucket policy; KMS key behind a toggle
- RDS PostgreSQL (Free Tier eligible class) behind a toggle; Secrets Manager for its password (managed by RDS)
- EFS behind a toggle

## Cost

Near zero by default; ALB, RDS and EFS are toggles. Check the [AWS Pricing Calculator](https://calculator.aws/) before you turn on a toggle.

## How to build it

Ask Claude Code in this repository: `/aws-lab Build 03-compute-storage`. It reads the account through the aws-* servers, writes the Terraform here following [conventions](../../../docs/conventions.md), runs the local checks and opens a pull request. CI plans it; you merge and approve the `lab` environment.

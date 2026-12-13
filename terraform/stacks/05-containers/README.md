# 05-containers: Containers

Status: **planned**. Nothing here is deployed; the stack folder has no `.tf` files yet, so CI skips it.

## Scope

- ECR repository with lifecycle policy and scan on push
- ECS on Fargate: a small service behind the ALB (toggle)
- A sample app built and pushed by GitHub Actions with OIDC
- EKS behind a toggle, deployed and destroyed in one session (the control plane is billed per hour)

## Cost

Near zero by default; Fargate tasks and EKS are toggles. Check the [AWS Pricing Calculator](https://calculator.aws/) before you turn on a toggle.

## How to build it

Ask Claude Code in this repository: `/aws-lab Build 05-containers`. It reads the account through the aws-* servers, writes the Terraform here following [conventions](../../../docs/conventions.md), runs the local checks and opens a pull request. CI plans it; you merge and approve the `lab` environment.

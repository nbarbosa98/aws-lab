# 02-network: Networking

Status: **planned**. Nothing here is deployed; the stack folder has no `.tf` files yet, so CI skips it.

## Scope

- VPC across two Availability Zones: public and private subnets, Internet gateway, route tables
- NAT gateway behind a toggle (`enable_nat_gateway`, default `false`): billed per hour plus data
- Gateway endpoints for S3 and DynamoDB (free); interface endpoints behind a toggle (billed per hour per AZ)
- Security groups and network ACLs; VPC flow logs to CloudWatch Logs with short retention
- Route 53 private hosted zone (billed per zone per month)

## Cost

About USD 1 a month by default; NAT and interface endpoints add tens of USD a month while on. Check the [AWS Pricing Calculator](https://calculator.aws/) before you turn on a toggle.

## How to build it

Ask Claude Code in this repository: `/aws-lab Build 02-network`. It reads the account through the aws-* servers, writes the Terraform here following [conventions](../../../docs/conventions.md), runs the local checks and opens a pull request. CI plans it; you merge and approve the `lab` environment.

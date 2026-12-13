# 04-operations: Operations

Status: **planned**. Nothing here is deployed; the stack folder has no `.tf` files yet, so CI skips it.

## Scope

- CloudWatch log groups with retention, metric alarms, a dashboard; SNS topic for alerts
- CloudTrail trail to an S3 bucket (management events, first trail free)
- AWS Config recorder and a few managed rules behind a toggle (billed per item recorded and rule evaluation)
- AWS Backup plan and vault for tagged resources, and a restore test
- Break-and-fix drills written up as incident notes

## Cost

A few USD a month; Config is a toggle. Check the [AWS Pricing Calculator](https://calculator.aws/) before you turn on a toggle.

## How to build it

Ask Claude Code in this repository: `/aws-lab Build 04-operations`. It reads the account through the aws-* servers, writes the Terraform here following [conventions](../../../docs/conventions.md), runs the local checks and opens a pull request. CI plans it; you merge and approve the `lab` environment.

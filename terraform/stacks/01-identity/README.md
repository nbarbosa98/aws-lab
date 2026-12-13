# 01-identity: Identity and access

Status: **planned**. Nothing here is deployed; the stack folder has no `.tf` files yet, so CI skips it.

## Scope

- IAM roles for workloads and teams under `/lab/`, each with the `awslab-workload-boundary` permissions boundary (from bootstrap)
- Team access through IAM Identity Center: groups and permission sets per team (`itops`, `ai`, `swe`, `sec`, `devops`). Identity Center lives in the management account: use the `aws-identity` MCP server (`/aws-orchestrate`) or a separate management-account configuration, not this stack
- Service control policies for allowed Regions and instance types: `aws-org` server or a management-account configuration
- IAM Access Analyzer policy validation of every policy in the stack (checkov + `aws accessanalyzer validate-policy` in CI)

## Cost

Free. Check the [AWS Pricing Calculator](https://calculator.aws/) before you turn on a toggle.

## How to build it

Ask Claude Code in this repository: `/aws-lab Build 01-identity`. It reads the account through the aws-* servers, writes the Terraform here following [conventions](../../../docs/conventions.md), runs the local checks and opens a pull request. CI plans it; you merge and approve the `lab` environment.

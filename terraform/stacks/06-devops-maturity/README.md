# 06-devops-maturity: DevOps maturity

Status: **planned**. Nothing here is deployed; the stack folder has no `.tf` files yet, so CI skips it.

## Scope

- Extract repeated code into versioned modules under `terraform/modules`, with `terraform test`
- checkov switched to hard-fail
- Scheduled drift detection already runs nightly (`drift-detection.yml`); add alerting on it
- Policy as code: Config rules and SCP documents kept in the repository and tested

## Cost

Free. Check the [AWS Pricing Calculator](https://calculator.aws/) before you turn on a toggle.

## How to build it

Ask Claude Code in this repository: `/aws-lab Build 06-devops-maturity`. It reads the account through the aws-* servers, writes the Terraform here following [conventions](../../../docs/conventions.md), runs the local checks and opens a pull request. CI plans it; you merge and approve the `lab` environment.

# Setup

One-time steps to connect this repo to your AWS lab account. Nothing here is automated on
purpose: these steps create the identities the automation uses. Nothing is deployed until you
run step 2 yourself.

## Prerequisites

- An **AWS Organization** with **IAM Identity Center** enabled, and a member account for the
  lab (create it under Organizations → Add an AWS account; keep workloads out of the management
  account). The aws-* MCP servers need Organizations and Identity Center too.
- An Identity Center user for you with `AdministratorAccess` on the lab account.
- Terraform `1.17.x`, AWS CLI v2, `gh`.

## 1. Sign in to the lab account

```bash
aws configure sso          # profile name e.g. awslab-admin, the lab account, AdministratorAccess
aws sso login --profile awslab-admin
export AWS_PROFILE=awslab-admin
aws sts get-caller-identity   # check: the lab account, not the management account
```

## 2. Bootstrap (local, once)

Run this in your own terminal, not through Claude Code: the aws-setup guard blocks
`terraform apply` from Claude on purpose.

```bash
cd terraform/bootstrap
terraform init
terraform apply
terraform output
```

What it creates: [terraform/bootstrap/README.md](../terraform/bootstrap/README.md). State stays
local in `terraform/bootstrap/terraform.tfstate` (git-ignored). Back it up privately, or migrate
it into the new bucket: add `backend "s3" { key = "bootstrap.tfstate", use_lockfile = true }`
to `versions.tf`, then `terraform init -migrate-state -backend-config="bucket=<bucket>" -backend-config="region=<region>"`.

## 3. GitHub repository variables

Settings → Secrets and variables → Actions → **Variables** (none of these are secrets):

| Variable | Value |
| --- | --- |
| `AWS_REGION` | bootstrap output `aws_region` |
| `TFSTATE_BUCKET` | bootstrap output `tfstate_bucket` |
| `AWS_ROLE_ARN_PLAN` | bootstrap output `aws_role_arn_plan` |
| `AWS_ROLE_ARN_APPLY` | bootstrap output `aws_role_arn_apply` |
| `BUDGET_CONTACT_EMAILS` | JSON list, e.g. `["you@example.com"]` |

The plan and apply jobs are skipped until these exist.

## 4. GitHub environment `lab`

Settings → Environments → New environment `lab`:
- Required reviewers: yourself.
- Deployment branches: `main` only.

The apply role trusts only jobs in this environment, so no apply runs without your approval.

## 5. Branch protection

Settings → Branches → add a rule (or ruleset) for `main`:
- Require a pull request before merging.
- Require status checks: `fmt, tflint, checkov`, and `plan 00-guardrails` once it has run.
- Block force pushes and deletions.

## 6. First run

Open a PR that changes something small in `terraform/stacks/00-guardrails`, check the plan
comment, merge, and approve the `lab` deployment. Then set up the agent:
[agent-and-mcp.md](agent-and-mcp.md).

## Running a stack locally (plan only)

```bash
cd terraform/stacks/00-guardrails
terraform init -backend-config="bucket=<TFSTATE_BUCKET>" -backend-config="region=<AWS_REGION>"
TF_VAR_budget_contact_emails='["you@example.com"]' terraform plan
```

## Teardown

- One phase: run the `terraform-destroy` workflow with the stack name (not allowed for
  `00-guardrails`).
- Everything: destroy stacks from the highest number down, then in `bootstrap` remove the
  `prevent_destroy` block, empty the state bucket (all versions) and run `terraform destroy`.

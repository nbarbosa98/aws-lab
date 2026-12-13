# aws-lab

A hands-on AWS lab, built entirely with **Terraform** and deployed through **GitHub Actions with
OIDC** (no access keys). The AWS twin of [az-lab](https://github.com/nbarbosa98/az-lab): the
same phases, guardrails and workflow on the other cloud.

Target path: **AWS Solutions Architect – Associate → DevOps Engineer – Professional**.

| | |
| --- | --- |
| Cloud | AWS, one lab member account in an Organization with IAM Identity Center |
| Region | Ireland (`eu-west-1`, short code `euw1`) |
| IaC | Terraform `~> 1.17`, AWS provider `~> 6.75` |
| State | S3, versioned, TLS only, native lock files, one state file per stack |
| CI/CD | PR: fmt, validate, tflint, checkov, plan comment. Main: apply after manual approval. Nightly drift check |
| Budget | USD 50/month with alerts at USD 10, 25, 50 and a forecast alert |

## Phases

| # | Stack | What you learn | Status |
| --- | --- | --- | --- |
| 0 | [`00-guardrails`](terraform/stacks/00-guardrails) | Budgets, anomaly detection, account defaults, Access Analyzer, sandbox | Code ready, not deployed |
| 1 | [`01-identity`](terraform/stacks/01-identity) | IAM roles and boundaries, Identity Center, SCPs | Planned |
| 2 | [`02-network`](terraform/stacks/02-network) | VPC, subnets, NAT, endpoints, SGs, flow logs, Route 53 | Planned |
| 3 | [`03-compute-storage`](terraform/stacks/03-compute-storage) | ASG + ALB, SSM, S3, KMS, RDS, EFS | Planned |
| 4 | [`04-operations`](terraform/stacks/04-operations) | CloudWatch, CloudTrail, Config, Backup, drills | Planned |
| 5 | [`05-containers`](terraform/stacks/05-containers) | ECR, ECS Fargate, EKS, app CI/CD | Planned |
| 6 | [`06-devops-maturity`](terraform/stacks/06-devops-maturity) | Modules, `terraform test`, policy as code | Planned |

Plan and decisions: [docs/plan.md](docs/plan.md).

## Repository layout

```
terraform/
  bootstrap/            one-off, run locally: state bucket, GitHub OIDC, CI roles, workload boundary
  stacks/NN-<phase>/    one root module and one state file per phase
  modules/              reusable modules shared by stacks
.github/workflows/      terraform-ci (PR), terraform-apply (main), terraform-destroy (manual), drift-detection (nightly)
.claude/                lab manifest and Claude Code settings for the agent
scripts/                helper scripts used by the workflows
docs/                   plan, setup, conventions, cost, architecture, agent
```

## Getting started

1. [docs/setup.md](docs/setup.md): run the bootstrap once, copy its outputs into GitHub variables,
   create the `lab` environment, protect `main`.
2. [docs/agent-and-mcp.md](docs/agent-and-mcp.md): open the repo in Claude Code, let it install the
   plugins, run `/aws-setup`.
3. [docs/agent-smoke-test.md](docs/agent-smoke-test.md): prove the agent and the guardrails.

Nothing is deployed until you run the bootstrap and approve an apply.

## How the agent fits in

Claude Code with the **aws-orchestrator** and the **aws-\*** MCP servers from
[claude-ecosystem](https://github.com/nbarbosa98/claude-ecosystem) does the lab work: `/aws-lab`
writes Terraform and opens the pull request (CI plans, you approve the apply), the servers read
the account to discover and verify, and `/aws-orchestrate` prototypes in the sandbox
(`env = sandbox`). The agent never applies, merges or approves.

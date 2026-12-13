# Lab plan

## Goal

One realistic AWS environment built in stages, each adding a skill that cloud engineering
interviews test. Terraform from day one, so IaC and CI/CD practice runs through every phase.
Track: AWS Solutions Architect – Associate, then DevOps Engineer – Professional. It mirrors
[az-lab](https://github.com/nbarbosa98/az-lab), so the same skills can be compared across clouds.

## Decisions

| Topic | Decision | Why / trade-off |
| --- | --- | --- |
| Accounts | One lab member account in an Organization with Identity Center | Workloads out of the management account; the MCP servers need Identity Center |
| Region | `eu-west-1` only | Broad service coverage in Europe; one Region keeps cost down |
| IaC | Terraform, one root module ("stack") per phase | Each phase has its own state and can be destroyed alone |
| State | S3, versioned, TLS only, native lock files (`use_lockfile`), no DynamoDB | DynamoDB locking is deprecated in recent Terraform |
| CI/CD | GitHub Actions + OIDC | No access keys anywhere |
| CI roles | `plan` (ReadOnlyAccess, PRs and drift) and `apply` (PowerUser + boundary-limited IAM, `lab` environment only) | A PR cannot change AWS; apply needs your approval; apply cannot escalate past the boundary |
| Agent | Claude Code with `aws-orchestrator` and the aws-* MCP servers, own Identity Center permission sets | It writes Terraform PRs, reads to verify, prototypes in the sandbox; it never applies |
| Tags | `team`, `env`, `phase`, `owner`, `managed-by` via `default_tags` | Cost allocation and the Terraform/agent boundary |

## Phases

| # | Stack | What you learn | Status |
| --- | --- | --- | --- |
| 0 | [`00-guardrails`](../terraform/stacks/00-guardrails) | Budgets, anomaly detection, account defaults, Access Analyzer, sandbox | Code ready, not deployed |
| 1 | [`01-identity`](../terraform/stacks/01-identity) | IAM roles and boundaries, Identity Center permission sets, SCPs | Planned |
| 2 | [`02-network`](../terraform/stacks/02-network) | VPC, subnets, routing, NAT (toggle), endpoints, SGs and NACLs, flow logs, Route 53 | Planned |
| 3 | [`03-compute-storage`](../terraform/stacks/03-compute-storage) | ASG + ALB, SSM, S3 lifecycle, KMS, RDS, EFS | Planned |
| 4 | [`04-operations`](../terraform/stacks/04-operations) | CloudWatch, CloudTrail, Config, Backup, drills | Planned |
| 5 | [`05-containers`](../terraform/stacks/05-containers) | ECR, ECS Fargate, EKS (briefly), app CI/CD | Planned |
| 6 | [`06-devops-maturity`](../terraform/stacks/06-devops-maturity) | Modules, `terraform test`, checkov hard-fail, policy as code | Planned |

## Working method

1. Read the phase README and the AWS docs for the service.
2. Build it by hand in the console once if it is new to you.
3. Write the Terraform yourself, or with `/aws-lab`; use the agent to review, verify and troubleshoot.
4. Open a PR, read the plan comment, merge, approve the apply.
5. Update the phase README and the diagram with what you learnt.

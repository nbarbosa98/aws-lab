# 00-guardrails: cost and account guardrails

Status: **code ready, not deployed**.

| Resource | Why | Cost |
| --- | --- | --- |
| `budget-awslab-monthly` | USD 50 budget; emails at USD 10, 25, 50 actual and 100% forecast | Free (first two budgets) |
| Cost Anomaly Detection monitor and daily subscription | Alerts on unusual spend; toggle `create_anomaly_monitor` (default `false`: an account has at most one services monitor, and AWS often creates one) | Free |
| S3 account public access block | No public buckets in the account | Free |
| EBS encryption by default | Every new volume encrypted | Free |
| AMI public sharing blocked | No accidental public AMIs | Free |
| IAM Access Analyzer (account) | External access findings | Free |
| `rg-sandbox-euw1` resource group | Lists everything tagged `env = sandbox`: the agent's prototypes | Free |

Budgets **alert**; they do not stop spending.

## What this stack cannot enforce

Allowed Regions, allowed instance types and required tags cannot be enforced from inside a
member account. They need a **service control policy** in the management account. Two ways:

- `/aws-setup` offers a guardrail SCP (Regions, monitoring and alerting denies) when you set up
  the MCP servers in write mode.
- `/aws-orchestrate` with the `aws-org` server can create and attach an SCP for instance types,
  approved on its page with the lockout check.

Until then, the conventions and the PR checklist are the guardrail.

## Inputs

| Variable | Source |
| --- | --- |
| `budget_contact_emails` | GitHub variable `BUDGET_CONTACT_EMAILS` (JSON list) |
| `region` | GitHub variable `AWS_REGION` |

# Cost

Budget: USD 50 a month, alerts at USD 10, 25 and 50 actual and at 100% forecast
(`00-guardrails`). Budgets alert; they do not stop resources.

| Default (always on) | Approximate monthly cost |
| --- | --- |
| Bootstrap (S3 state, IAM, OIDC) | Cents |
| 00-guardrails (budget, analyzer, account defaults, resource group) | Free |

Billed by the hour, so behind toggles that default to `false` and destroyed after a session:
NAT gateway, interface VPC endpoints, Application Load Balancer, EKS control plane, RDS, EFS,
public IPv4 addresses, AWS Config recording. Use the `terraform-destroy` workflow at the end of
a session. Prices change: check the [AWS Pricing Calculator](https://calculator.aws/) before
turning a toggle on.

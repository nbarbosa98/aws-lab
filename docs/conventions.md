# Conventions

## Region and accounts

- One Region: `eu-west-1` (Ireland, code `euw1`). Global services (IAM, Route 53, CloudFront,
  Budgets) are fine.
- One lab member account. The management account holds Organizations, Identity Center and
  SCPs only, never workloads.

## Names

`<type>-awslab-<purpose>-<regioncode>-<nn>`, lowercase, e.g. `vpc-awslab-core-euw1-01`,
`sg-awslab-web-euw1-01`. S3 buckets add the account ID for global uniqueness:
`s3-awslab-<purpose>-<account>-euw1`. IAM roles: `role-<purpose>` under path `/lab/`.

## Tags

Set once per stack in the provider's `default_tags`:

| Tag | Values |
| --- | --- |
| `team` | `itops`, `ai`, `swe`, `sec`, `devops`, `common` |
| `env` | `lab`, or `sandbox` for agent prototypes |
| `phase` | stack folder name, e.g. `02-network` |
| `owner` | your name |
| `managed-by` | `terraform`, or `agent` / `manual` for sandbox experiments |

Anything tagged `managed-by = terraform` is changed only through Terraform.

## IAM

- No IAM users and no access keys. People use Identity Center; CI uses OIDC; workloads use roles.
- Every role a stack creates: path `/lab/`, permissions boundary
  `arn:aws:iam::<account>:policy/lab/awslab-workload-boundary` (read it with a data source, never
  paste the account ID). The apply role cannot create a role without it.

## Compute

- Allowed instance types: `t4g.nano`, `t4g.micro`, `t4g.small`, `t3.micro`, `t3.small`.
  Enforce with an SCP once one is attached (see `00-guardrails`).
- IMDSv2 required, encrypted volumes, SSM Session Manager instead of SSH, stop at 19:00.

## Cost

Anything billed by the hour (NAT gateway, interface endpoints, load balancers, EKS, RDS, EFS,
public IPv4 addresses) goes behind a boolean toggle that defaults to `false`. See [cost.md](cost.md).

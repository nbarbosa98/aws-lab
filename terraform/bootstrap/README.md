# bootstrap

Run **once, locally**, by you, in the lab account. It creates what everything else trusts:

| Resource | Details |
| --- | --- |
| S3 bucket `tfstate-awslab-<account>-<region>` | Versioned, SSE-S3, public access blocked, TLS only, old versions expire after 90 days, `prevent_destroy`. One key per stack, S3 native locking (`use_lockfile`) |
| GitHub OIDC provider | `token.actions.githubusercontent.com`, audience `sts.amazonaws.com` (set `create_github_oidc_provider = false` if the account has one) |
| Role `/ci/github-awslab-plan` | Trusted by `repo:<repo>:pull_request` and `repo:<repo>:ref:refs/heads/main` (drift). `ReadOnlyAccess` + state read/write |
| Role `/ci/github-awslab-apply` | Trusted only by `repo:<repo>:environment:lab`. `PowerUserAccess` + IAM limited to roles, policies and instance profiles under `/lab/` that carry the workload boundary; cannot touch `/ci/` roles or the boundary |
| Policy `/lab/awslab-workload-boundary` | Permissions boundary for every role the stacks create: no IAM writes, no Organizations, account or Identity Center changes, no access to the state bucket |

Steps are in [docs/setup.md](../../docs/setup.md). State stays local (`terraform.tfstate`,
git-ignored): keep a private backup, or migrate it into the bucket under key
`bootstrap.tfstate`.

`ReadOnlyAccess` on the plan role can read S3 object contents in the account. Terraform plan needs
broad reads. Keep secrets in Secrets Manager or SSM SecureString, not in S3, and confirm with the
IAM policy simulator that the plan role cannot read their values.

## What changes

<!-- Which stack/phase, and what resources are added, changed or destroyed. -->

## Why

<!-- The skill or exam objective this covers. -->

## Checklist

- [ ] `terraform fmt` and `terraform validate` pass locally
- [ ] Plan reviewed in the PR comment; no unexpected destroys or replacements
- [ ] New resources carry the required tags (provider `default_tags`) and live in the lab Region
- [ ] New IAM roles are under `/lab/` with the `awslab-workload-boundary` boundary; no IAM users or access keys
- [ ] Any EC2 instance has a stop schedule; any expensive resource is behind a toggle with a teardown note
- [ ] No secrets, emails, account IDs or tfvars committed
- [ ] Docs / diagram updated if the architecture changed

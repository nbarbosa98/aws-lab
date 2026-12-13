# Modules

Reusable modules shared by the stacks. Each module has a `README.md`, `variables.tf` with
descriptions and validation, `outputs.tf`, a `CHANGELOG.md`, and `tests/*.tftest.hcl` run by CI
(`terraform test`). Phase 6 versions them.

Planned first module: `ec2-instance` (SSM-managed, no SSH key, IMDSv2 only, encrypted root
volume, a stop schedule at 19:00 through an EventBridge Scheduler rule, role under `/lab/` with
the workload boundary).

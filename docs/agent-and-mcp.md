# AWS agent and MCP servers

The lab is built and run through Claude Code with the **aws-orchestrator** and the **aws-\***
MCP servers from [claude-ecosystem](https://github.com/nbarbosa98/claude-ecosystem). Lasting
infrastructure is Terraform: the agent writes it and opens the pull request, CI plans it, and
you approve the apply. The MCP servers are how the agent sees the account, and how it
prototypes in the sandbox.

## Setup (once per machine)

The full order, from cloud prerequisites to the first build, with a done-when check per step:
[lab readiness checklist](https://github.com/nbarbosa98/claude-ecosystem/blob/main/docs/general/lab-readiness.md).

You need: Claude Code, Node.js 22, Terraform `1.17.x`, AWS CLI v2, `gh`, a browser and an OS
secret store (macOS Keychain, Windows, or `secret-tool` on Linux). Run it on your own machine,
not in a cloud container: approvals and Identity Center sign-ins open in your browser.
Finish [setup.md](setup.md) first (Organization, Identity Center, lab account).

1. **Clone and open:** `gh repo clone nbarbosa98/aws-lab`, `cd aws-lab`, `claude`.
2. **Trust the folder.** `.claude/settings.json` adds the `claude-agents` marketplace and enables
   the nine AWS plugins, so Claude Code offers to install them. If it does not:
   `/plugin marketplace add nbarbosa98/claude-ecosystem`, then install each plugin listed under
   `enabledPlugins` with `/plugin install <name>@claude-agents`. Restart Claude Code.
3. **Sign in as yourself** with an administrator permission set, in a terminal:
   `aws configure sso` then `aws sso login`. Setup refuses the root user.
4. **Run `/aws-setup`.** It reads the preset in [`.claude/lab.json`](../.claude/lab.json) and asks
   only for your Identity Center user name, the accounts (the lab account; add the management
   account if you want Organizations and Identity Center reads), break-glass permission sets to
   protect, and the guardrail choice for writes. Choose **opt-out** for this lab: `attach` puts
   an SCP on the organization root that denies CloudTrail and Config changes to every principal
   in member accounts, the Terraform apply role included, so `04-operations` could not be
   applied. Claude's execution roles keep their own region and monitoring denies either way.
   Approve on the local page.
5. **Check:** run stage 1 of the [smoke test](agent-smoke-test.md).

The preset (change any of it at the question in step 4):

| Server | Mode | Why |
| --- | --- | --- |
| `aws-resources` | read and write | Inventory through Cloud Control; sandbox prototypes |
| `aws-stacks` | read | Deployments are Terraform, not CloudFormation |
| `aws-security` | read | GuardDuty, Security Hub, Config, CloudTrail, Access Analyzer status and findings |
| `aws-cost` | read | The budget is Terraform (`00-guardrails`); cost, forecast and anomaly reads |
| `aws-org` | read | SCPs and accounts (needs the management account in the profile) |
| `aws-identity` | read | Permission sets and assignments (needs the management account in the profile) |

`aws-resources` in write mode only writes the Cloud Control resource types signed into its
settings at setup. The preset in `.claude/lab.json` lists a small set (DynamoDB tables, security
groups, log groups, S3 buckets, SNS topics, SQS queues, SSM parameters); `/aws-setup` shows it and
you can change it there. IAM types are left out on purpose: IAM goes through Terraform. Any other
type is refused, and changing the list means running `/aws-setup` for that platform again.

## What each part can do

| Part | Identity | Rights |
| --- | --- | --- |
| Specialists (subagents) | Through the servers' read tools only | Read, and build plans that change nothing |
| Each `aws-*` server | Its own Identity Center permission set per platform and mode, made by `/aws-setup`, signed in through your browser | Read sets: view-only. Write sets: pass an execution role with the Claude boundary |
| `/aws-orchestrate` (main session) | Executes a server plan only with the run ID your approval page returned | What the execution role allows, minus what the server refuses |
| GitHub Actions | `/ci/github-awslab-plan` and `-apply` (OIDC, from `terraform/bootstrap`) | Plan on PRs and nightly; apply only in the `lab` environment |

## Daily use

| You say | What happens |
| --- | --- |
| "Build the phase 2 network" | `/aws-lab`: reads the account, writes `02-network`, runs fmt / validate / tflint, asks once, opens the PR, reports the plan comment |
| "The apply finished, check it" | `/aws-lab` verify: every declared resource read live, expected vs found |
| "Is the lab still what the code says?" | Specialists read and compare; differences become a proposed PR. The nightly `drift-detection` workflow does the same with `plan` |
| "What did the lab cost this month?" | `aws-cost` reads |
| "Any security findings?" | `aws-security` reads |
| "Prototype an SQS queue in the sandbox, then delete it" | `/aws-orchestrate`: one approval page, then a revert |
| "Tear down 02-network" | `/aws-lab`: the `terraform-destroy` workflow, which still waits for your approval in `lab` |

## Rules for the agent

1. Read anything; write through MCP only for sandbox resources (`env = sandbox`).
2. Anything worth keeping becomes a Terraform change in a pull request. Never an MCP write on a
   resource tagged `managed-by = terraform`.
3. Tag sandbox resources `env = sandbox`, `managed-by = agent`, and delete them at the end of a session.
4. Never apply, destroy, import or merge; never approve the `lab` environment.
5. Only `eu-west-1`; only the instance types in [conventions.md](conventions.md).
6. Never write secrets, keys, emails or account IDs into the repo.

These rules are also in [`CLAUDE.md`](../CLAUDE.md), which Claude Code loads in this repository.

## Maintenance

- `/aws-setup status`: settings check per profile.
- `/aws-setup remove`: deletes only what setup created.
- `/plugin marketplace update claude-agents`: pulls new plugin versions.

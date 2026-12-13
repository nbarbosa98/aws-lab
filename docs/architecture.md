# Architecture

```mermaid
flowchart LR
  subgraph GH[GitHub nbarbosa98/aws-lab]
    PR[pull request] -->|OIDC: plan role\nReadOnly| PLAN[terraform plan\ncomment]
    MAIN[main] -->|OIDC: apply role\n'lab' env approval| APPLY[terraform apply]
    CRON[nightly] -->|OIDC: plan role| DRIFT[drift issue]
  end
  subgraph ORG[AWS Organization]
    MGMT[management account\nIdentity Center, SCPs]
    subgraph LAB[lab account, eu-west-1]
      STATE[(S3 state\nlock files)]
      G0[00-guardrails\nbudget, analyzer, defaults]
      SBX[env=sandbox\nagent prototypes]
      STACKS[01..06 stacks]
    end
  end
  APPLY --> G0 & STACKS
  PLAN -.read.-> LAB
  AGENT[Claude + aws-* MCP servers\nIdentity Center permission sets] -.read.-> LAB
  AGENT -->|prototypes, approval page| SBX
  AGENT -.Terraform PR.-> PR
  MGMT -.permission sets.-> AGENT
```

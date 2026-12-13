data "aws_caller_identity" "current" {}

locals {
  region_code = "euw1"

  tags = {
    team         = "itops"
    env          = "lab"
    phase        = "00-guardrails"
    owner        = var.owner
    "managed-by" = "terraform"
  }
}

# ---------------------------------------------------------------------------
# Cost guardrail: monthly budget with alerts at USD 10 / 25 / 50 actual spend and
# a 100% forecast warning. Budgets alert; they do NOT stop spending.
# ---------------------------------------------------------------------------

resource "aws_budgets_budget" "lab" {
  name         = "budget-awslab-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.budget_amount)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  dynamic "notification" {
    for_each = var.budget_alert_amounts
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = floor(notification.value / var.budget_amount * 100)
      threshold_type             = "PERCENTAGE"
      notification_type          = "ACTUAL"
      subscriber_email_addresses = var.budget_contact_emails
    }
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = var.budget_contact_emails
  }
}

# Cost Anomaly Detection (free). Off by default: an account has at most one
# services monitor, and AWS creates a default one in many accounts.
resource "aws_ce_anomaly_monitor" "services" {
  count             = var.create_anomaly_monitor ? 1 : 0
  name              = "awslab-services"
  monitor_type      = "DIMENSIONAL"
  monitor_dimension = "SERVICE"
}

resource "aws_ce_anomaly_subscription" "daily" {
  count            = var.create_anomaly_monitor ? 1 : 0
  name             = "awslab-anomalies-daily"
  frequency        = "DAILY"
  monitor_arn_list = [aws_ce_anomaly_monitor.services[0].arn]

  dynamic "subscriber" {
    for_each = var.budget_contact_emails
    content {
      type    = "EMAIL"
      address = subscriber.value
    }
  }

  threshold_expression {
    dimension {
      key           = "ANOMALY_TOTAL_IMPACT_ABSOLUTE"
      match_options = ["GREATER_THAN_OR_EQUAL"]
      values        = [tostring(var.anomaly_threshold_usd)]
    }
  }
}

# ---------------------------------------------------------------------------
# Account-wide safe defaults (all free).
# ---------------------------------------------------------------------------

resource "aws_s3_account_public_access_block" "this" {
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_ebs_encryption_by_default" "this" {
  enabled = true
}

resource "aws_ec2_image_block_public_access" "this" {
  state = "block-new-sharing"
}

# External access findings for this account (the unused-access analyzer is paid; not used).
resource "aws_accessanalyzer_analyzer" "account" {
  analyzer_name = "aa-awslab-account-${local.region_code}"
  type          = "ACCOUNT"
}

# ---------------------------------------------------------------------------
# Sandbox: where the agent prototypes through the aws-* MCP servers. AWS has no
# resource groups as containers, so the sandbox is a tag (env = sandbox) and
# this tag-query group lists what is in it.
# ---------------------------------------------------------------------------

resource "aws_resourcegroups_group" "sandbox" {
  name        = "rg-sandbox-${local.region_code}"
  description = "Everything tagged env=sandbox: agent prototypes, deleted at the end of a session."

  resource_query {
    query = jsonencode({
      ResourceTypeFilters = ["AWS::AllSupported"]
      TagFilters = [{
        Key    = "env"
        Values = ["sandbox"]
      }]
    })
  }

  tags = merge(local.tags, { team = "common", phase = "sandbox" })
}

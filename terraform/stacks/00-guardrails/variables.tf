variable "region" {
  description = "The lab's one AWS Region."
  type        = string
  default     = "eu-west-1"
}

variable "owner" {
  description = "Value of the owner tag."
  type        = string
  default     = "nelson"
}

variable "budget_amount" {
  description = "Monthly budget in USD. Budgets alert; they do not stop spending."
  type        = number
  default     = 50
}

variable "budget_alert_amounts" {
  description = "Actual-spend alert levels in USD."
  type        = list(number)
  default     = [10, 25, 50]
}

variable "budget_contact_emails" {
  description = "Emails for budget and anomaly alerts. Set via TF_VAR_budget_contact_emails (GitHub variable BUDGET_CONTACT_EMAILS), never commit them in a public repo."
  type        = list(string)
  sensitive   = true

  validation {
    condition     = length(var.budget_contact_emails) > 0
    error_message = "Set at least one email in the BUDGET_CONTACT_EMAILS GitHub variable."
  }
}

variable "create_anomaly_monitor" {
  description = "Create a Cost Anomaly Detection services monitor. Leave false if the account already has one (new accounts often get a default one): an account can have only one."
  type        = bool
  default     = false
}

variable "anomaly_threshold_usd" {
  description = "Alert on anomalies whose total impact is at least this many USD."
  type        = number
  default     = 5
}

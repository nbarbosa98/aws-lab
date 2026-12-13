output "account_id" {
  description = "The lab account."
  value       = data.aws_caller_identity.current.account_id
}

output "budget_name" {
  description = "Monthly budget."
  value       = aws_budgets_budget.lab.name
}

output "sandbox_group" {
  description = "Resource group listing the sandbox (tag env=sandbox)."
  value       = aws_resourcegroups_group.sandbox.name
}

output "access_analyzer_arn" {
  description = "Account access analyzer."
  value       = aws_accessanalyzer_analyzer.account.arn
}

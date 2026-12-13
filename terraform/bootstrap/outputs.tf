output "aws_region" {
  description = "GitHub variable AWS_REGION."
  value       = var.region
}

output "tfstate_bucket" {
  description = "GitHub variable TFSTATE_BUCKET."
  value       = aws_s3_bucket.state.bucket
}

output "aws_role_arn_plan" {
  description = "GitHub variable AWS_ROLE_ARN_PLAN."
  value       = aws_iam_role.github_plan.arn
}

output "aws_role_arn_apply" {
  description = "GitHub variable AWS_ROLE_ARN_APPLY."
  value       = aws_iam_role.github_apply.arn
}

output "workload_boundary_arn" {
  description = "Permissions boundary every role in the stacks must carry (also readable by name in the stacks)."
  value       = aws_iam_policy.workload_boundary.arn
}

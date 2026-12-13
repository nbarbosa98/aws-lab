variable "region" {
  description = "The lab's one AWS Region."
  type        = string
  default     = "eu-west-1"
}

variable "github_repository" {
  description = "GitHub repository (owner/name) whose workflows may assume the CI roles."
  type        = string
  default     = "nbarbosa98/aws-lab"

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repository))
    error_message = "Use owner/name."
  }
}

variable "approval_environment" {
  description = "GitHub environment whose jobs may assume the apply role. It must require your approval."
  type        = string
  default     = "lab"
}

variable "owner" {
  description = "Value of the owner tag."
  type        = string
  default     = "nelson"
}

variable "create_github_oidc_provider" {
  description = "Create the GitHub OIDC provider. Set false if the account already has one for token.actions.githubusercontent.com."
  type        = bool
  default     = true
}

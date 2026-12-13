terraform {
  required_version = "~> 1.17"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }

  # Bootstrap state stays local (git-ignored): this configuration creates the
  # state bucket. Keep a private backup, or migrate it into the bucket with
  # key "bootstrap.tfstate" once it exists (docs/setup.md).
}

provider "aws" {
  region = var.region

  default_tags {
    tags = local.tags
  }
}

locals {
  github_repo  = "repo:beutah@41953391/identity-as-code@1509634800"
  state_bucket = "arn:aws:s3:::identity-as-code-state-e383b891"
}

# AWS learns to recognize GitHub's tokens
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# Only this repository, and only from main or a pull request
data "aws_iam_policy_document" "github_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "${local.github_repo}:ref:refs/heads/main",
        "${local.github_repo}:pull_request",
      ]
    }
  }
}

# Your own module again, so the policy control comes with it
module "github_plan" {
  source = "./modules/iam-role"

  name         = "github-plan"
  description  = "Read-only role for Terraform plans in GitHub Actions"
  trust_policy = data.aws_iam_policy_document.github_trust.json
  policy_arn   = "arn:aws:iam::aws:policy/SecurityAudit"
}

# It may read this project's state file, and never write it
data "aws_iam_policy_document" "read_state" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [local.state_bucket]
  }

  statement {
    actions   = ["s3:GetObject"]
    resources = ["${local.state_bucket}/identity-as-code/terraform.tfstate"]
  }
}

resource "aws_iam_role_policy" "read_state" {
  name   = "read-terraform-state"
  role   = "github-plan"
  policy = data.aws_iam_policy_document.read_state.json

  depends_on = [module.github_plan]
}
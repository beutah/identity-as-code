# A pretend AWS: these tests never touch a real account
mock_provider "aws" {}

variables {
  name         = "test-auditor"
  description  = "Test role"
  policy_arn   = "arn:aws:iam::aws:policy/SecurityAudit"
  trust_policy = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
}

run "role_uses_the_name_it_is_given" {
  command = plan

  module {
    source = "./modules/iam-role"
  }

  assert {
    condition     = aws_iam_role.this.name == "test-auditor"
    error_message = "The role should use the name passed to the module."
  }
}

run "role_allows_only_one_policy" {
  command = plan

  module {
    source = "./modules/iam-role"
  }

  assert {
    condition     = length(aws_iam_role_policy_attachments_exclusive.this.policy_arns) == 1
    error_message = "The role must allow exactly one managed policy."
  }

  assert {
    condition     = contains(aws_iam_role_policy_attachments_exclusive.this.policy_arns, var.policy_arn)
    error_message = "The only allowed policy must be the one passed in."
  }
}

run "bad_policy_address_is_refused" {
  command = plan

  module {
    source = "./modules/iam-role"
  }

  variables {
    policy_arn = "AdministratorAccess"
  }

  expect_failures = [var.policy_arn]
}
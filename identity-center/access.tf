locals {
  identity_store_id = one(data.aws_ssoadmin_instances.this.identity_store_ids)
}

# Who: a group with you in it
resource "aws_identitystore_group" "auditors" {
  identity_store_id = local.identity_store_id
  display_name      = "lab-auditors"
  description       = "Read-only security reviewers"
}

data "aws_identitystore_user" "me" {
  identity_store_id = local.identity_store_id

  alternate_identifier {
    unique_attribute {
      attribute_path  = "UserName"
      attribute_value = "beutah"
    }
  }
}

resource "aws_identitystore_group_membership" "me" {
  identity_store_id = local.identity_store_id
  group_id          = aws_identitystore_group.auditors.group_id
  member_id         = data.aws_identitystore_user.me.user_id
}

# What: the permission set and its policy
resource "aws_ssoadmin_permission_set" "auditor" {
  name             = "SecurityAuditor"
  description      = "Read-only security review"
  instance_arn     = local.instance_arn
  session_duration = "PT1H"
}

resource "aws_ssoadmin_managed_policy_attachment" "auditor" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.auditor.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"

  depends_on = [aws_ssoadmin_account_assignment.auditor]
}

# Where: join the group, the permission set and the account
resource "aws_ssoadmin_account_assignment" "auditor" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.auditor.arn

  principal_type = "GROUP"
  principal_id   = aws_identitystore_group.auditors.group_id

  target_type = "AWS_ACCOUNT"
  target_id   = local.sandbox_id
}
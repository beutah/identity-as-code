locals {
  identity_store_id = one(data.aws_ssoadmin_instances.this.identity_store_ids)

  access = {
    auditor = {
      name        = "SecurityAuditor"
      description = "Read-only security review"
      policy      = "SecurityAudit"
      duration    = "PT1H"
      group       = "lab-auditors"
      group_note  = "Read-only security reviewers"
    }
    developer = {
      name        = "LambdaDeveloper"
      description = "Builds and runs Lambda functions"
      policy      = "AWSLambda_FullAccess"
      duration    = "PT2H"
      group       = "lab-developers"
      group_note  = "People who build Lambda functions"
    }
  }
}

# Who
resource "aws_identitystore_group" "this" {
  for_each = local.access

  identity_store_id = local.identity_store_id
  display_name      = each.value.group
  description       = each.value.group_note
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
  for_each = local.access

  identity_store_id = local.identity_store_id
  group_id          = aws_identitystore_group.this[each.key].group_id
  member_id         = data.aws_identitystore_user.me.user_id
}

# What
resource "aws_ssoadmin_permission_set" "this" {
  for_each = local.access

  name             = each.value.name
  description      = each.value.description
  instance_arn     = local.instance_arn
  session_duration = each.value.duration
}

resource "aws_ssoadmin_managed_policy_attachment" "this" {
  for_each = local.access

  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.key].arn
  managed_policy_arn = "arn:aws:iam::aws:policy/${each.value.policy}"

  depends_on = [aws_ssoadmin_account_assignment.this]
}

# Where
resource "aws_ssoadmin_account_assignment" "this" {
  for_each = local.access

  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.key].arn

  principal_type = "GROUP"
  principal_id   = aws_identitystore_group.this[each.key].group_id

  target_type = "AWS_ACCOUNT"
  target_id   = local.sandbox_id
}
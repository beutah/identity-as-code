moved {
  from = aws_identitystore_group.auditors
  to   = aws_identitystore_group.this["auditor"]
}

moved {
  from = aws_identitystore_group_membership.me
  to   = aws_identitystore_group_membership.me["auditor"]
}

moved {
  from = aws_ssoadmin_permission_set.auditor
  to   = aws_ssoadmin_permission_set.this["auditor"]
}

moved {
  from = aws_ssoadmin_managed_policy_attachment.auditor
  to   = aws_ssoadmin_managed_policy_attachment.this["auditor"]
}

moved {
  from = aws_ssoadmin_account_assignment.auditor
  to   = aws_ssoadmin_account_assignment.this["auditor"]
}
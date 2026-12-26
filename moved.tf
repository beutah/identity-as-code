moved {
  from = aws_iam_role.lab["auditor"]
  to   = module.role["auditor"].aws_iam_role.this
}
moved {
  from = aws_iam_role.lab["developer"]
  to   = module.role["developer"].aws_iam_role.this
}
moved {
  from = aws_iam_role.lab["break-glass"]
  to   = module.role["break-glass"].aws_iam_role.this
}
moved {
  from = aws_iam_role_policy_attachment.lab["auditor"]
  to   = module.role["auditor"].aws_iam_role_policy_attachment.this
}
moved {
  from = aws_iam_role_policy_attachment.lab["developer"]
  to   = module.role["developer"].aws_iam_role_policy_attachment.this
}
moved {
  from = aws_iam_role_policy_attachment.lab["break-glass"]
  to   = module.role["break-glass"].aws_iam_role_policy_attachment.this
}
moved {
  from = aws_iam_role_policy_attachments_exclusive.lab["auditor"]
  to   = module.role["auditor"].aws_iam_role_policy_attachments_exclusive.this
}
moved {
  from = aws_iam_role_policy_attachments_exclusive.lab["developer"]
  to   = module.role["developer"].aws_iam_role_policy_attachments_exclusive.this
}
moved {
  from = aws_iam_role_policy_attachments_exclusive.lab["break-glass"]
  to   = module.role["break-glass"].aws_iam_role_policy_attachments_exclusive.this
}
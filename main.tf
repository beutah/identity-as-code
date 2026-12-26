data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }
}

resource "aws_iam_role" "lab" {
  for_each = local.roles

  name               = "lab-${each.key}"
  description        = each.value.description
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

resource "aws_iam_role_policy_attachment" "lab" {
  for_each = local.roles

  role       = aws_iam_role.lab[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/${each.value.policy}"
}

moved {
  from = aws_iam_role.auditor
  to   = aws_iam_role.lab["auditor"]
}

moved {
  from = aws_iam_role_policy_attachment.auditor
  to   = aws_iam_role_policy_attachment.lab["auditor"]
}
resource "aws_iam_role_policy_attachments_exclusive" "lab" {
  for_each = local.roles

  role_name   = aws_iam_role.lab[each.key].name
  policy_arns = [aws_iam_role_policy_attachment.lab[each.key].policy_arn]
}
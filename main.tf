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

module "role" {
  source   = "./modules/iam-role"
  for_each = local.roles

  name         = "lab-${each.key}"
  description  = each.value.description
  trust_policy = data.aws_iam_policy_document.trust.json
  policy_arn   = "arn:aws:iam::aws:policy/${each.value.policy}"
}
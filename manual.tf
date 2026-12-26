import {
  to = aws_iam_role.manual
  id = "lab-manual"
}

resource "aws_iam_role" "manual" {
  name               = "lab-manual"
  description        = "Created by hand"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}
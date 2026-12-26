data "aws_ssoadmin_instances" "this" {}

data "aws_organizations_organization" "this" {}

locals {
  instance_arn = one(data.aws_ssoadmin_instances.this.arns)

  sandbox_id = one([
    for account in data.aws_organizations_organization.this.accounts :
    account.id if account.name == "sandbox-dev"
  ])
}

output "instance_arn" {
  value = local.instance_arn
}

output "sandbox_id" {
  value = local.sandbox_id
}
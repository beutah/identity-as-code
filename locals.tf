locals {
  roles = {
    auditor = {
      description = "Read-only security review"
      policy      = "SecurityAudit"
    }
    developer = {
      description = "Builds and runs Lambda functions"
      policy      = "AWSLambda_FullAccess"
    }
    "break-glass" = {
      description = "Emergency administrator access"
      policy      = "AdministratorAccess"
    }
  }
}

output "signed_in_as" {
  description = "The AWS identity Terraform is using"
  value       = data.aws_caller_identity.current.arn
}
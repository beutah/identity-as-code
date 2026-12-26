variable "name" {
  description = "Name of the role"
  type        = string
}

variable "description" {
  description = "What the role is for"
  type        = string
}

variable "trust_policy" {
  description = "JSON policy saying who can use the role"
  type        = string
}

variable "policy_arn" {
  description = "The only managed policy the role may have"
  type        = string

  validation {
    condition     = startswith(var.policy_arn, "arn:aws:iam::")
    error_message = "policy_arn must be a full IAM policy ARN."
  }
}
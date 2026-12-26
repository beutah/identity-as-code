terraform {
  backend "s3" {
    bucket       = "identity-as-code-state-e383b891"
    key          = "identity-as-code/terraform.tfstate"
    region       = "us-west-2"
    encrypt      = true
    use_lockfile = true
  }
}
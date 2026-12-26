# identity-as-code

Managing who can access what in AWS and Okta, through Terraform.

> Work in progress. This is a lab project using test accounts.

## What I learned

### Drift that Terraform does not see by default

I attached AdministratorAccess to a read-only role by hand. Terraform
reported no changes, because it only checks what the code asks it to manage.

After I added an `aws_iam_role_policy_attachments_exclusive` resource, the
next plan showed the extra policy and the apply removed it.

**Still not covered:** inline policies, and new roles created outside the code.
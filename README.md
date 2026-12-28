# Identity as Code

AWS and Okta access, managed in Terraform. It covers who can reach what, how that access changes when someone joins, moves or leaves, and what happens when somebody changes it by hand.

This is a lab. Every person in it is made up.

## What it does

- **IAM roles** built from one list, through a module that removes any extra managed policy
- **AWS IAM Identity Center** groups, permission sets and account assignments for two teams
- **Okta** groups and rules, where a person's department decides their group
- **Joiner, Mover, Leaver** run end to end with test users
- **Tests** for the role module that need no cloud access
- **A pipeline** that tests every change and shows the Terraform plan on each pull request

## How it fits together

```mermaid
flowchart LR
  code[Terraform code]
  code --> roles[IAM roles]
  code --> idc[IAM Identity Center]
  code --> okta[Okta]
  roles --> sandbox[Sandbox account]
  idc -->|permission sets| sandbox
  okta -->|department rules| groups[Okta groups]
  code -.->|separate state per area| s3[(Encrypted S3 state)]
```

| Folder | What it manages |
|---|---|
| Main folder | IAM roles in the sandbox account |
| `modules/iam-role` | The reusable role, with the policy control built in |
| `identity-center` | Permission sets and assignments, managed from the management account |
| `okta` | Groups, group rules and test users |
| `tests` | Tests for the role module |

Each area has its own state, so a change to the roles cannot touch the management account.

## What I learned

**A plan does not catch every manual change.** I attached `AdministratorAccess` to a read-only role by hand, and Terraform did not report it. `aws_iam_role_policy_attachment` only checks that its own policy is attached. Adding `aws_iam_role_policy_attachments_exclusive` made the extra policy show up in the plan and removed it on apply. That control is now part of the module, and a test protects it.

**Deactivating a user does not clean up their groups.** After I deactivated a test user in Okta, they were still listed in the group a rule had put them in. Group rules skip inactive users, so a leaver process has to remove memberships as well.

**Live access can be reorganized safely.** I moved three roles into a module with `moved` blocks. The plan showed nothing to add, change or destroy.

## Security choices

- People sign in with temporary credentials through IAM Identity Center. There are no long-lived AWS keys.
- Terraform signs in to Okta as its own OAuth service app, using a key pair and two scopes.
- State is encrypted, versioned and locked in S3. It is never committed, because it can hold secrets.
- I tested what each permission set blocks, not only what it allows.
- GitHub Actions signs in to AWS with OIDC, so there are no stored keys. The role is read-only, and only this repository can use it.

## Known limits

- The roles trust the whole sandbox account. In production I would name the exact people or services, and require MFA for `break-glass`.
- Terraform's Okta app has the Organization Administrator role. In production it would have a custom role covering only the groups it manages.
- Test users are in Terraform only for the lab. In production, the HR system would be the source of truth for people, and Terraform would manage groups, rules and policies.
- Okta and AWS are not connected yet. Their groups share names, not members.
- Inline policies are not controlled yet. Only managed policies are.
- The pipeline plans but does not apply, and it covers only the IAM roles. Identity Center and Okta changes are still run by hand.

## Run the tests

You need Terraform 1.10 or later. These commands do not touch a real account:

```bash
terraform init -backend=false
terraform test
```

## Next

- Apply from the pipeline, after a person approves
- SCIM between Okta and IAM Identity Center
- A mock HR system as the source of truth for joiners, movers and leavers

---

Built by Beutah Monyoncho · [beutahmonyoncho.com](https://beutahmonyoncho.com)
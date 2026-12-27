variable "owner_email" {
  description = "Address that receives mail for the test users"
  type        = string
}

locals {
  teams = {
    auditors = {
      group       = "lab-auditors"
      description = "Read-only security reviewers"
      department  = "Security"
    }
    developers = {
      group       = "lab-developers"
      description = "People who build Lambda functions"
      department  = "Engineering"
    }
  }

  # Made-up people, for testing only
  # Leavers: set status to DEPROVISIONED. Do not delete their lines.
  people = {
    "amina.test" = {
      first_name = "Amina"
      last_name  = "Test"
      department = "Security"
      status     = "ACTIVE"
    }
    "daniel.test" = {
      first_name = "Daniel"
      last_name  = "Test"
      department = "Security"
      status     = "ACTIVE"
    }
    "grace.test" = {
      first_name = "Grace"
      last_name  = "Test"
      department = "Engineering"
      status     = "DEPROVISIONED"
    }
  }
}

resource "okta_group" "team" {
  for_each = local.teams

  name        = each.value.group
  description = each.value.description
}

# Department decides the group
resource "okta_group_rule" "team" {
  for_each = local.teams

  name                  = "${each.value.group}-by-department"
  status                = "ACTIVE"
  group_assignments     = [okta_group.team[each.key].id]
  expression_value      = "user.department==\"${each.value.department}\""
  remove_assigned_users = true
}

resource "random_password" "person" {
  for_each = local.people

  length      = 24
  min_lower   = 1
  min_upper   = 1
  min_numeric = 1
  min_special = 1
}

resource "okta_user" "person" {
  for_each = local.people

  first_name = each.value.first_name
  last_name  = each.value.last_name
  login      = "${each.key}@example.com"
  email      = replace(var.owner_email, "@", "+${each.key}@")
  department = each.value.department
  status     = each.value.status
  password   = random_password.person[each.key].result
}
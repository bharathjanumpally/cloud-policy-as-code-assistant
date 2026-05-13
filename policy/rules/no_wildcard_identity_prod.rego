package rules.no_wildcard_identity_prod

import data.lib.terraform as tf
import data.lib.exceptions as ex

rule_id := "no_wildcard_identity_prod"

deny[msg] {
  rc := tf.after_resources[_]
  tf.is_prod(rc)
  not exempt(rc)

  tf.type(rc) == "aws_iam_policy"
  a := tf.after(rc)
  policy_str := object.get(a, "policy", "")

  policy_str != ""
  p := json.unmarshal(policy_str)

  some s
  s := p.Statement[_]
  lower(s.Effect) == "allow"
  (s.Action == "*" or s.Resource == "*")

  msg := sprintf("%s: Prod IAM policy must not allow wildcard Action/Resource.", [tf.address(rc)])
}

deny[msg] {
  rc := tf.after_resources[_]
  tf.is_prod(rc)
  not exempt(rc)

  tf.type(rc) == "google_project_iam_binding"
  a := tf.after(rc)
  role := lower(object.get(a, "role", ""))

  role == "roles/owner" or role == "roles/editor"

  msg := sprintf("%s: Prod GCP IAM should avoid broad role %s.", [tf.address(rc), a.role])
}

deny[msg] {
  rc := tf.after_resources[_]
  tf.is_prod(rc)
  not exempt(rc)

  tf.type(rc) == "azurerm_role_assignment"
  a := tf.after(rc)
  role := lower(object.get(a, "role_definition_name", ""))

  role == "owner" or role == "contributor"

  msg := sprintf("%s: Prod Azure RBAC should avoid %s at broad scope.", [tf.address(rc), a.role_definition_name])
}

exempt(rc) {
  ex.match_exception(rule_id, provider_of(rc), tf.type(rc), tf.address(rc))
}

provider_of(rc) = "aws" { startswith(tf.type(rc), "aws_") }
provider_of(rc) = "gcp" { startswith(tf.type(rc), "google_") }
provider_of(rc) = "azure" { startswith(tf.type(rc), "azurerm_") }
provider_of(rc) = "any" { true }

package rules.key_rotation_required

import data.lib.terraform as tf
import data.lib.exceptions as ex

rule_id := "key_rotation_required"

deny[msg] {
  rc := tf.after_resources[_]
  not exempt(rc)

  tf.type(rc) == "aws_kms_key"
  a := tf.after(rc)

  not (a.enable_key_rotation == true or a.rotation_period_in_days != null)

  msg := sprintf("%s: Enable AWS KMS key rotation (enable_key_rotation=true or rotation_period_in_days set).", [tf.address(rc)])
}

deny[msg] {
  rc := tf.after_resources[_]
  not exempt(rc)

  tf.type(rc) == "google_kms_crypto_key"
  a := tf.after(rc)

  rp := object.get(a, "rotation_period", "")
  rp == ""

  msg := sprintf("%s: Set rotation_period for GCP KMS crypto key.", [tf.address(rc)])
}

deny[msg] {
  rc := tf.after_resources[_]
  not exempt(rc)

  tf.type(rc) == "azurerm_key_vault_key"
  a := tf.after(rc)

  object.get(a, "rotation_policy", null) == null

  msg := sprintf("%s: Define rotation_policy for Azure Key Vault key.", [tf.address(rc)])
}

exempt(rc) {
  ex.match_exception(rule_id, provider_of(rc), tf.type(rc), tf.address(rc))
}

provider_of(rc) = "aws" { startswith(tf.type(rc), "aws_") }
provider_of(rc) = "gcp" { startswith(tf.type(rc), "google_") }
provider_of(rc) = "azure" { startswith(tf.type(rc), "azurerm_") }
provider_of(rc) = "any" { true }

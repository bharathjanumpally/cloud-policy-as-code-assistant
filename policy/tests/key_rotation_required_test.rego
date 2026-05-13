package rules.key_rotation_required_test

import data.rules.key_rotation_required as r

test_aws_kms_rotation_missing_denied {
  input := {"resource_changes":[{"address":"aws_kms_key.k","type":"aws_kms_key","change":{"after":{"enable_key_rotation":false}}}]}
  count(r.deny with input as input) == 1
}

test_gcp_rotation_missing_denied {
  input := {"resource_changes":[{"address":"google_kms_crypto_key.k","type":"google_kms_crypto_key","change":{"after":{}}}]}
  count(r.deny with input as input) == 1
}

test_azure_rotation_missing_denied {
  input := {"resource_changes":[{"address":"azurerm_key_vault_key.k","type":"azurerm_key_vault_key","change":{"after":{}}}]}
  count(r.deny with input as input) == 1
}

test_aws_rotation_ok {
  input := {"resource_changes":[{"address":"aws_kms_key.k","type":"aws_kms_key","change":{"after":{"enable_key_rotation":true}}}]}
  count(r.deny with input as input) == 0
}

package rules.no_public_object_storage_test

import data.rules.no_public_object_storage as r

test_aws_missing_flag_denied {
  input := {"resource_changes":[
    {"address":"aws_s3_bucket_public_access_block.example","type":"aws_s3_bucket_public_access_block",
      "change":{"after":{"block_public_acls":true,"block_public_policy":false,"ignore_public_acls":true,"restrict_public_buckets":true}}}
  ]}
  count(r.deny with input as input) == 1
}

test_gcp_allusers_denied {
  input := {"resource_changes":[
    {"address":"google_storage_bucket_iam_member.public","type":"google_storage_bucket_iam_member","change":{"after":{"member":"allUsers"}}}
  ]}
  count(r.deny with input as input) == 1
}

test_azure_public_blob_denied {
  input := {"resource_changes":[
    {"address":"azurerm_storage_account.sa","type":"azurerm_storage_account","change":{"after":{"allow_blob_public_access":true}}}
  ]}
  count(r.deny with input as input) == 1
}

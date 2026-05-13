package rules.no_public_object_storage

import data.lib.terraform as tf
import data.lib.exceptions as ex

rule_id := "no_public_object_storage"

deny[msg] {
  rc := tf.after_resources[_]
  not exempt(rc)

  tf.type(rc) == "aws_s3_bucket_public_access_block"
  a := tf.after(rc)

  not (a.block_public_acls == true
    and a.block_public_policy == true
    and a.ignore_public_acls == true
    and a.restrict_public_buckets == true)

  msg := sprintf("%s: Enable S3 Public Access Block (all four flags true).", [tf.address(rc)])
}

deny[msg] {
  rc := tf.after_resources[_]
  not exempt(rc)

  tf.type(rc) == "google_storage_bucket_iam_member"
  a := tf.after(rc)
  m := lower(a.member)
  m == "allusers" or m == "allauthenticatedusers"

  msg := sprintf("%s: GCS bucket IAM must not grant access to %s (public).", [tf.address(rc), a.member])
}

deny[msg] {
  rc := tf.after_resources[_]
  not exempt(rc)

  tf.type(rc) == "google_storage_bucket_iam_binding"
  a := tf.after(rc)

  some x
  x := a.members[_]
  lx := lower(x)
  lx == "allusers" or lx == "allauthenticatedusers"

  msg := sprintf("%s: GCS bucket IAM binding must not include %s (public).", [tf.address(rc), x])
}

deny[msg] {
  rc := tf.after_resources[_]
  not exempt(rc)

  tf.type(rc) == "azurerm_storage_account"
  a := tf.after(rc)

  not (a.allow_blob_public_access == false)

  msg := sprintf("%s: Set allow_blob_public_access=false for Azure Storage.", [tf.address(rc)])
}

exempt(rc) {
  ex.match_exception(rule_id, provider_of(rc), tf.type(rc), tf.address(rc))
}

provider_of(rc) = "aws" { startswith(tf.type(rc), "aws_") }
provider_of(rc) = "gcp" { startswith(tf.type(rc), "google_") }
provider_of(rc) = "azure" { startswith(tf.type(rc), "azurerm_") }
provider_of(rc) = "any" { true }

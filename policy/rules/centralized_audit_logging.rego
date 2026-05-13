package rules.centralized_audit_logging

import data.lib.terraform as tf
import data.lib.exceptions as ex

rule_id := "centralized_audit_logging"

deny[msg] {
  not exempt_global
  not aws_org_cloudtrail_present
  msg := "AWS: No org-level multi-region CloudTrail with log validation detected in plan."
}

deny[msg] {
  not exempt_global
  not gcp_audit_config_present
  msg := "GCP: No IAM audit config detected in plan (org/project)."
}

deny[msg] {
  not exempt_global
  not azure_diagnostic_present
  msg := "Azure: No diagnostic setting detected in plan for activity log export."
}

aws_org_cloudtrail_present {
  rc := tf.after_resources[_]
  tf.type(rc) == "aws_cloudtrail"
  a := tf.after(rc)
  a.is_multi_region_trail == true
  a.is_organization_trail == true
  a.enable_log_file_validation == true
}

gcp_audit_config_present {
  rc := tf.after_resources[_]
  t := tf.type(rc)
  t == "google_organization_iam_audit_config" or t == "google_project_iam_audit_config"
}

azure_diagnostic_present {
  rc := tf.after_resources[_]
  tf.type(rc) == "azurerm_monitor_diagnostic_setting"
}

exempt_global {
  ex.match_exception(rule_id, "any", "any", "*")
}

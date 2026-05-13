package rules.centralized_audit_logging_test

import data.rules.centralized_audit_logging as r

test_denies_when_none_present {
  input := {"resource_changes":[]}
  count(r.deny with input as input) == 3
}

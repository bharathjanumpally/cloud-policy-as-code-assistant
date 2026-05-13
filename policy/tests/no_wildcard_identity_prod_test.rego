package rules.no_wildcard_identity_prod_test

import data.rules.no_wildcard_identity_prod as r

test_aws_wildcard_in_prod_denied {
  input := {"resource_changes":[
    {"address":"aws_iam_policy.p","type":"aws_iam_policy","change":{"after":{
      "tags":{"env":"prod"},
      "policy":"{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"*\",\"Resource\":\"*\"}]}"
    }}}
  ]}
  count(r.deny with input as input) == 1
}

test_non_prod_not_denied {
  input := {"resource_changes":[
    {"address":"aws_iam_policy.p","type":"aws_iam_policy","change":{"after":{
      "tags":{"env":"dev"},
      "policy":"{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"*\",\"Resource\":\"*\"}]}"
    }}}
  ]}
  count(r.deny with input as input) == 0
}

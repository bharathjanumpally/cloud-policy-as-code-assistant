package lib.exceptions

default exceptions := []

# Expect exceptions loaded as data.exceptions (YAML/JSON). If your YAML uses a top-level key, adapt accordingly.
exceptions := data.exceptions { data.exceptions }

match_exception(rule_id, provider, resource_type, address) {
  ex := exceptions[_]
  ex.rule_id == rule_id
  (ex.provider == provider or ex.provider == "any")
  (ex.resource_type == resource_type or ex.resource_type == "any")
  (ex.address == address or (ex.address_prefix != null; startswith(address, ex.address_prefix)))
}

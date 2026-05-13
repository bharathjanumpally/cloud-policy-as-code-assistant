package lib.terraform

default resource_changes := []

resource_changes := input.resource_changes { input.resource_changes }

after_resources[rc] {
  rc := resource_changes[_]
  rc.change.after != null
}

after(rc) = a { a := rc.change.after } else = {} { true }

type(rc) = t { t := rc.type }
address(rc) = a { a := rc.address }

is_prod(rc) {
  a := after(rc)
  tags := object.get(a, "tags", {})
  env := lower(object.get(tags, "env", object.get(tags, "environment", "")))
  env == "prod" or env == "production"
}

is_prod(rc) {
  a := after(rc)
  labels := object.get(a, "labels", {})
  env := lower(object.get(labels, "env", object.get(labels, "environment", "")))
  env == "prod" or env == "production"
}

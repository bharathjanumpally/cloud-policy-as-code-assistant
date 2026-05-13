import fs from 'node:fs';

const payload = {
  profile: "generic",
  rule_id_hint: "no_public_object_storage",
  rule_text: "No public object storage across AWS S3, GCP GCS, and Azure Blob. Disallow public principals/members and require provider-native public access prevention settings."
};

fs.writeFileSync('/tmp/pac_generate.json', JSON.stringify(payload, null, 2));
console.log("Wrote /tmp/pac_generate.json");
console.log(`
Run:
  curl -s http://localhost:8088/generate \
    -H "Content-Type: application/json" \
    -d @/tmp/pac_generate.json | jq .

Try policy tests (requires opa):
  npm run opa:test
`);

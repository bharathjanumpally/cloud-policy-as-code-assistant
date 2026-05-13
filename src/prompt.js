export function profileInstruction(profile) {
  switch ((profile || 'generic').toLowerCase()) {
    case 'soc2': return 'Emphasize monitoring cadence, change management, and evidence-driven exceptions.';
    case 'nist': return 'Use control-intent language and audit rationale; be explicit about assumptions.';
    case 'pci': return 'Be conservative; emphasize segmentation, encryption, logging, and scope boundaries.';
    default: return 'Be practical and cloud-agnostic; focus on enforceable guardrails.';
  }
}

export function buildGenerationPrompt({ rule_text, rule_id_hint, profile }) {
  return [
    { role: 'system', content: 'Return ONLY valid JSON. No markdown. No extra text.' },
    { role: 'user', content: `PROFILE: ${(profile||'generic').toLowerCase()}
${profileInstruction(profile)}

RULE_ID_HINT: ${rule_id_hint || '(none)'}
RULE_TEXT:
${rule_text}

Generate multi-cloud OPA/Rego policies targeting Terraform plan JSON for AWS/GCP/Azure when possible.
Provide:
- policy/rules/<rule_id>.rego
- policy/tests/<rule_id>_test.rego
- exceptions/exceptions.yaml template
- rationale and notes

Use existing helper libs:
- policy/lib/terraform.rego
- policy/lib/exceptions.rego` }
  ];
}

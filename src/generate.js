import { buildGenerationPrompt } from './prompt.js';
import { ollamaChat } from './ollama.js';

export function extractJsonObject(text) {
  const start = text.indexOf('{');
  const end = text.lastIndexOf('}');
  if (start === -1 || end === -1 || end <= start) throw new Error('Model did not return a JSON object');
  return text.slice(start, end + 1);
}

export function ruleBasedValidate(gen) {
  const paths = new Set((gen.rego_files || []).map(f => f.path));
  const rid = gen.rule_id;
  const need = [`policy/rules/${rid}.rego`, `policy/tests/${rid}_test.rego`];
  for (const p of need) if (!paths.has(p)) throw new Error(`Missing required rego_files entry: ${p}`);

  if (!gen.exceptions_template?.path?.startsWith('exceptions/')) throw new Error('exceptions_template.path must be under exceptions/');
  const ruleFile = gen.rego_files.find(f => f.path === `policy/rules/${rid}.rego`)?.content ?? '';
  if (!/deny\s*\[/.test(ruleFile)) throw new Error('Rule policy must define deny[...] messages');
  return true;
}

export async function generatePolicyBundle({ host, model, rule_text, rule_id_hint, profile }) {
  const messages = buildGenerationPrompt({ rule_text, rule_id_hint, profile });
  const raw = await ollamaChat({ host, model, messages });
  const jsonText = extractJsonObject(raw);
  return JSON.parse(jsonText);
}

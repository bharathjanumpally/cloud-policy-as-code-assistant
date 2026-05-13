import express from 'express';
import morgan from 'morgan';
import { createValidator } from './src/schema.js';
import { generatePolicyBundle, ruleBasedValidate } from './src/generate.js';

function env(name, fallback) { return process.env[name] ?? fallback; }

const OLLAMA_HOST = env('OLLAMA_HOST', 'http://localhost:11434');
const POLICY_GEN_MODEL = env('POLICY_GEN_MODEL', 'cloud-pac-assistant');
const PORT = parseInt(env('PORT', '8088'), 10);

const validate = createValidator();
const app = express();
app.use(express.json({ limit: '2mb' }));
app.use(morgan('dev'));

app.get('/health', (_req, res) => res.json({ ok: true, ollama: OLLAMA_HOST, model: POLICY_GEN_MODEL }));

app.post('/generate', async (req, res) => {
  try {
    const { rule_text, rule_id_hint = null, profile = 'generic' } = req.body ?? {};
    if (!rule_text || typeof rule_text !== 'string') return res.status(400).json({ error: 'rule_text (string) is required' });

    const gen = await generatePolicyBundle({ host: OLLAMA_HOST, model: POLICY_GEN_MODEL, rule_text, rule_id_hint, profile });

    const ok = validate(gen);
    if (!ok) return res.status(422).json({ error: 'Schema validation failed', validationErrors: validate.errors ?? [] });

    ruleBasedValidate(gen);
    res.json({ result: gen });
  } catch (e) {
    res.status(500).json({ error: String(e?.message ?? e) });
  }
});

app.listen(PORT, () => console.log(`Cloud PaC Assistant API listening on http://localhost:${PORT}`));

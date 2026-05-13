import Ajv from 'ajv';
import addFormats from 'ajv-formats';

export const generationSchema = {
  type: 'object',
  additionalProperties: false,
  required: ['rule_id','title','description','providers_supported','target_inputs','rego_files','exceptions_template','rationale','notes'],
  properties: {
    rule_id: { type: 'string', pattern: '^[a-z0-9_]+$' },
    title: { type: 'string', minLength: 1 },
    description: { type: 'string', minLength: 1 },
    providers_supported: { type: 'array', items: { type: 'string', enum: ['aws','gcp','azure'] }, minItems: 1 },
    target_inputs: { type: 'array', items: { type: 'string', enum: ['terraform_plan_json'] }, minItems: 1 },
    rego_files: { type: 'array', minItems: 2, items: {
      type: 'object', additionalProperties: false, required: ['path','content'],
      properties: { path: { type: 'string', minLength: 1 }, content: { type: 'string', minLength: 1 } }
    }},
    exceptions_template: { type: 'object', additionalProperties: false, required: ['path','content'],
      properties: { path: { type: 'string', minLength: 1 }, content: { type: 'string', minLength: 1 } }
    },
    rationale: { type: 'string', minLength: 1 },
    notes: { type: 'array', items: { type: 'string' } }
  }
};

export function createValidator() {
  const ajv = new Ajv({ allErrors: true, strict: false });
  addFormats(ajv);
  return ajv.compile(generationSchema);
}

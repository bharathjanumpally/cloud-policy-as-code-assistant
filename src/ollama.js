export async function ollamaChat({ host, model, messages }) {
  const url = new URL('/api/chat', host).toString();
  const res = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ model, messages, stream: false })
  });
  if (!res.ok) {
    const t = await res.text();
    throw new Error(`Ollama chat failed: ${res.status} ${t}`);
  }
  const json = await res.json();
  return json?.message?.content ?? '';
}

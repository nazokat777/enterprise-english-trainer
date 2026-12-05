// Mr. Vaysaqi uchun SERVER PROKSI (Vercel funksiyasi).
//
// Gemini kaliti FAQAT Vercel muhit o'zgaruvchisida (GEMINI_API_KEY) turadi -
// brauzerga, repoga va ilova kodiga tushmaydi. Ilova bu manzilga murojaat
// qiladi, funksiya kalitni qo'shib Google'ga uzatadi.
//
//   GET  /api/tutor  -> {ok: true|false}  (kalit sozlanganmi)
//   POST /api/tutor  -> Gemini generateContent shaklidagi javob
//
// Ikkita ta'minotchi: ANTHROPIC_API_KEY bo'lsa Claude (Sonnet 5.5, past
// "effort" - tez va arzon) ishlatiladi, yo'q bo'lsa GEMINI_API_KEY (Gemini).
// Ilova har ikki holatda ham bir xil Gemini shaklidagi so'rov/javob bilan
// ishlaydi - proksi o'zi tarjima qiladi.

const MODELS = new Set([
  'gemini-2.5-flash',
  'gemini-2.5-flash-lite',
  'gemini-2.0-flash',
  'gemini-2.0-flash-lite',
]);
const MAX_BODY = 40000; // belgi: suhbat tarixi + tizim ko'rsatmasi uchun yetarli
const MAX_OUT_TOKENS = 600;

const CLAUDE_MODEL = 'claude-sonnet-5-5';
const CLAUDE_MAX_TOKENS = 1500; // fikrlash tokenlari ham shu ichida

// Gemini shakli -> Claude, so'ng javobni yana Gemini shakliga qaytaradi.
async function askClaude(key, body) {
  const sys = ((body.system_instruction || {}).parts || [])
    .map((p) => (p && p.text) || '')
    .join('\n')
    .trim();
  const messages = [];
  for (const c of body.contents || []) {
    const text = ((c && c.parts) || []).map((p) => (p && p.text) || '').join('');
    if (!text.trim()) continue;
    const role = c.role === 'model' ? 'assistant' : 'user';
    const last = messages[messages.length - 1];
    if (last && last.role === role) last.content += '\n' + text; // ketma-ket bir xil rol
    else messages.push({ role, content: text });
  }
  if (!messages.length || messages[0].role !== 'user') {
    return { ok: false, status: 400, message: "bo'sh suhbat" };
  }
  try {
    const r = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: {
        'content-type': 'application/json',
        'x-api-key': key,
        'anthropic-version': '2023-06-01',
      },
      body: JSON.stringify({
        model: CLAUDE_MODEL,
        max_tokens: CLAUDE_MAX_TOKENS,
        ...(sys ? { system: sys } : {}),
        output_config: { effort: 'low' },
        messages,
      }),
    });
    const j = await r.json().catch(() => ({}));
    if (!r.ok) {
      return {
        ok: false,
        status: r.status,
        message: (j.error && j.error.message) || 'Claude xatosi',
      };
    }
    const text = (j.content || [])
      .filter((b) => b.type === 'text')
      .map((b) => b.text)
      .join('')
      .trim();
    if (!text) return { ok: false, status: 502, message: 'Claude javob bermadi' };
    return { ok: true, json: { candidates: [{ content: { role: 'model', parts: [{ text }] } }] } };
  } catch (e) {
    return { ok: false, status: 502, message: "Claude'ga ulanib bo'lmadi" };
  }
}

module.exports = async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  const key = process.env.GEMINI_API_KEY;
  const claudeKey = process.env.ANTHROPIC_API_KEY;

  if (req.method === 'GET') {
    return res.status(200).json({ ok: Boolean(key || claudeKey) });
  }
  if (req.method !== 'POST') return res.status(405).json({ error: 'method' });
  if (!key && !claudeKey) return res.status(503).json({ error: { message: 'AI kaliti serverda sozlanmagan' } });

  // Boshqa saytlar kvotani sarflamasin (to'liq himoya emas, lekin oddiy suiiste'molni to'sadi).
  const host = req.headers.host || '';
  const origin = req.headers.origin || '';
  if (origin && !origin.includes(host)) return res.status(403).json({ error: 'origin' });

  let body = req.body;
  try {
    if (typeof body === 'string') body = JSON.parse(body);
  } catch (_) {
    return res.status(400).json({ error: 'json' });
  }
  if (!body || typeof body !== 'object') return res.status(400).json({ error: 'body' });
  if (JSON.stringify(body).length > MAX_BODY) return res.status(413).json({ error: 'size' });

  if (claudeKey) {
    const out = await askClaude(claudeKey, body);
    if (out.ok) return res.status(200).json(out.json);
    if (!key) return res.status(out.status).json({ error: { message: out.message } });
    // Claude ishlamasa va Gemini kaliti ham bo'lsa - Gemini'ga o'tamiz.
  }

  const model = MODELS.has(body.model) ? body.model : 'gemini-2.5-flash';
  const payload = {
    system_instruction: body.system_instruction,
    contents: body.contents,
    generationConfig: {
      ...(body.generationConfig || {}),
      maxOutputTokens: Math.min(
        Number((body.generationConfig || {}).maxOutputTokens) || 400,
        MAX_OUT_TOKENS,
      ),
    },
  };

  try {
    const r = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
      {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-goog-api-key': key },
        body: JSON.stringify(payload),
      },
    );
    const text = await r.text();
    res.status(r.status).setHeader('content-type', 'application/json');
    return res.send(text);
  } catch (e) {
    return res.status(502).json({ error: { message: 'Google AI ga ulanib bo\'lmadi' } });
  }
};

// One-off: rewrites the "Explained simply" paragraph of every part (the `kid` field) in a professional,
// plain-English tone, and saves the drafts to tool/kid_drafts.json for review.
//   node tool/rewrite_kid.js
const fs = require('fs');
const os = require('os');
const path = require('path');

const PROJECT = 'automation-engineer-app';
const BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;
const AI_KEY = 'AIzaSyBZ4whJmWczSjpOF8ybStZA05QIiKI6Cbk';
const MODEL = process.env.HI_MODEL || 'gemini-3.5-flash-lite';
const OUT = path.join(__dirname, 'kid_drafts.json');

async function token() {
  const store = JSON.parse(fs.readFileSync(path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json'), 'utf8'));
  const api = require(path.join(process.env.APPDATA, 'npm', 'node_modules', 'firebase-tools', 'lib', 'api.js'));
  const r = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ refresh_token: store.tokens.refresh_token, client_id: api.clientId(), client_secret: api.clientSecret(), grant_type: 'refresh_token' }),
  });
  return (await r.json()).access_token;
}

const STYLE = `You are a professional technical writer for an industrial training app used by technicians, ITI and diploma students and young engineers in India.
Rewrite the paragraph below that explains a component in plain words.
- Professional, calm, confident tone, like a well-written training manual. Not childish, not chatty, no jokes, no exclamation marks.
- Do not address the reader as a child. No words like "grown-up", "magic", "friend", "imagine you are".
- Plain English with short sentences (max ~20 words each), 2–4 sentences, under 70 words in total.
- You may keep one everyday or shop-floor comparison if it truly helps, stated briefly and accurately.
- Keep every technical fact correct. Do not add new numbers or claims.
Return only the rewritten paragraph as plain text.`;

async function rewrite(name, kid) {
  for (let a = 1; a <= 5; a++) {
    const r = await fetch(`https://firebasevertexai.googleapis.com/v1beta/projects/${PROJECT}/models/${MODEL}:generateContent`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'x-goog-api-key': AI_KEY },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: STYLE }] },
        contents: [{ role: 'user', parts: [{ text: `Component: ${name}\nParagraph: ${kid}` }] }],
        generationConfig: { temperature: 0.3 },
      }),
    });
    const j = await r.json();
    if (!j.error) return j.candidates[0].content.parts.filter((p) => p.text && !p.thought).map((p) => p.text).join('').trim();
    console.log('  retry', a, j.error.message.slice(0, 80));
    await new Promise((res) => setTimeout(res, 8000 * a));
  }
  throw new Error('gave up ' + name);
}

(async () => {
  const t = await token();
  const r = await fetch(`${BASE}/parts?pageSize=300&mask.fieldPaths=name&mask.fieldPaths=kid`, { headers: { Authorization: 'Bearer ' + t } });
  const docs = (await r.json()).documents;
  const out = fs.existsSync(OUT) ? JSON.parse(fs.readFileSync(OUT, 'utf8')) : {};
  for (const d of docs) {
    const id = d.name.split('/').pop();
    if (out[id]) continue;
    const name = d.fields.name.stringValue, kid = d.fields.kid.stringValue;
    out[id] = { name, old: kid, new: await rewrite(name, kid) };
    fs.writeFileSync(OUT, JSON.stringify(out, null, 1));
    console.log('ok', id);
  }
})().catch((e) => { console.error(e.message); process.exit(1); });

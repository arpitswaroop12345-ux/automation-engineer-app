// Makes the Hindi version of the learning content (courses, lessons, quiz, BOP parts) with Gemini
// and stores it in each Firestore document as a `hi` field. The English fields are not touched.
//
//   node tool/translate_hi.js translate   -> translates what is new or changed, saves tool/hi_cache.json
//   node tool/translate_hi.js upload      -> writes the `hi` field of every document from the cache
//
// Re-run both after changing English content: unchanged documents are skipped (hash of the English text).
const fs = require('fs');
const os = require('os');
const path = require('path');
const crypto = require('crypto');

const PROJECT = 'automation-engineer-app';
const BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;
const AI_KEY = 'AIzaSyBZ4whJmWczSjpOF8ybStZA05QIiKI6Cbk'; // web app key from firebase_options.dart
const AI_URL = (m) => `https://firebasevertexai.googleapis.com/v1beta/projects/${PROJECT}/models/${m}:generateContent`;
const MODEL = process.env.HI_MODEL || 'gemini-3.5-flash-lite'; // flash has only 20 free requests a day
const CACHE = path.join(__dirname, 'hi_cache.json');

// ---------- Firestore REST ----------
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

function decode(v) {
  if ('stringValue' in v) return v.stringValue;
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return v.doubleValue;
  if ('booleanValue' in v) return v.booleanValue;
  if ('nullValue' in v) return null;
  if ('timestampValue' in v) return v.timestampValue;
  if ('arrayValue' in v) return (v.arrayValue.values || []).map(decode);
  if ('mapValue' in v) return decodeFields(v.mapValue.fields || {});
  return null;
}
const decodeFields = (f) => Object.fromEntries(Object.entries(f).map(([k, v]) => [k, decode(v)]));

function encode(x) {
  if (x === null || x === undefined) return { nullValue: null };
  if (typeof x === 'string') return { stringValue: x };
  if (typeof x === 'number') return Number.isInteger(x) ? { integerValue: String(x) } : { doubleValue: x };
  if (typeof x === 'boolean') return { booleanValue: x };
  if (Array.isArray(x)) return { arrayValue: { values: x.map(encode) } };
  return { mapValue: { fields: Object.fromEntries(Object.entries(x).map(([k, v]) => [k, encode(v)])) } };
}

async function list(t, col) {
  const out = [];
  let page = '';
  do {
    const r = await fetch(`${BASE}/${col}?pageSize=300${page ? '&pageToken=' + page : ''}`, { headers: { Authorization: 'Bearer ' + t } });
    const j = await r.json();
    if (j.error) throw new Error(JSON.stringify(j.error));
    for (const d of j.documents || []) out.push({ id: d.name.split('/').pop(), data: decodeFields(d.fields || {}) });
    page = j.nextPageToken || '';
  } while (page);
  return out;
}

// ---------- What gets translated ----------
const pick = (o, keys) => Object.fromEntries(keys.filter((k) => o[k] != null && o[k] !== '').map((k) => [k, o[k]]));

// A lesson section for translation. Formulas stay as they are; only what each symbol means (after ' | ')
// is translated, as `where`. "Study more" parts (`more`) are sections too.
function sectionSource(s) {
  const f = s.formulas || [];
  const where = f.length && f.every((x) => x.includes(' | ')) ? f.map((x) => x.slice(x.indexOf(' | ') + 3)) : null;
  const more = (s.more || []).map(sectionSource);
  return { ...pick(s, ['heading', 'body', 'caption']), ...(where ? { where } : {}), ...(more.length ? { more } : {}) };
}

// After translation: put each formula back together (English formula + translated symbol meanings).
function rejoinFormulas(hiSections, enSections) {
  (hiSections || []).forEach((h, k) => {
    const en = (enSections || [])[k];
    if (!h || !en) return;
    if (h.where) {
      h.formulas = en.formulas.map((x, n) => x.slice(0, x.indexOf(' | ')) + ' | ' + h.where[n]);
      delete h.where;
    }
    if (h.more) rejoinFormulas(h.more, en.more);
  });
}

function source(col, d) {
  if (col === 'modules') return pick(d, ['title', 'meta']);
  if (col === 'lessons')
    return {
      ...pick(d, ['title', 'intro', 'diagramCaption', 'stepsTitle', 'steps', 'safety']),
      sections: (d.sections || []).map(sectionSource),
      quiz: (d.quiz || []).map((q) => pick(q, ['question', 'options', 'explanation'])),
    };
  return {
    ...pick(d, ['name', 'short', 'kid', 'how', 'choose', 'wiringSteps', 'safety']),
    formulas: (d.formulas || []).map((f) => pick(f, ['name', 'where'])),
  };
}

// Same keys, same array lengths, strings everywhere a string was.
function sameShape(a, b, at = '') {
  if (typeof a === 'string') return typeof b === 'string' && b.trim() ? null : `${at}: not text`;
  if (Array.isArray(a)) {
    if (!Array.isArray(b) || a.length !== b.length) return `${at}: list length ${b && b.length} != ${a.length}`;
    for (let i = 0; i < a.length; i++) { const e = sameShape(a[i], b[i], `${at}[${i}]`); if (e) return e; }
    return null;
  }
  if (!b || typeof b !== 'object') return `${at}: not an object`;
  for (const k of Object.keys(a)) { const e = sameShape(a[k], b[k], `${at}.${k}`); if (e) return e; }
  return null;
}

const STYLE = `You translate learning content of an Indian industrial-automation training app into Hindi.
Readers are technicians, ITI and diploma students whose English is weak and whose Hindi is also basic.

Rules:
- Write like a professional technical writer of a good training manual: clear, calm, respectful (use आप), in simple standard Hindi in Devanagari.
- Not chatty or childish: no jokes, no exclamation marks, no slang, no "दोस्त", no filler. Short, complete sentences. No difficult, Sanskrit or textbook words (not "विद्युत धारा", "प्रतिरोध", "संधारित्र", "अनुप्रयोग"). If a simple Hindi word is not common in Indian factories, keep the English word.
- Keep technical terms in English, written in Latin letters: voltage, current, resistance, motor, contactor, relay, PLC, sensor, VFD, MCB, bearing, gearbox, torque, tolerance, wiring, panel, coil, load, power, earthing, etc.
- Keep every number, unit, symbol, formula, model number, brand name and standard exactly as written (24 V, 2.2 kW, Ω, I = V ÷ R, IEC 60204, Siemens 3RT2015, NO/NC, A1/A2).
- Keep the meaning exact. Do not add or drop facts. Keep quiz options in the same order and the same number of options.
- Hindi words MUST be in Devanagari script (और, है, के, में). Never write Hindi in Roman letters (not "aur", "hai", "matlab"). Latin letters only for the English technical words. No other scripts.
- In "where" strings (what each formula symbol means), keep every symbol before " = ", every " = " and every "; " separator exactly as written, and keep units in brackets; translate only the meaning words.
- Lines that start with "|" are table rows: keep every "|", the same number of cells and every line break; translate only the words inside the cells.
- Return JSON with exactly the same structure, keys and list lengths as the input; translate only the string values.`;

// Hindi written in Latin letters ("Motor aur relay ke beech") instead of Devanagari.
function romanHindi(x) {
  if (typeof x === 'string') return !/[\u0900-\u097F]/.test(x) && /\b(aur|hai|hain|ke|ki|ko|mein|matlab|nahi|kya|kyun|jab|toh|wala|wali)\b/i.test(x) ? x : null;
  if (x && typeof x === 'object') for (const v of Object.values(x)) { const r = romanHindi(v); if (r) return r; }
  return null;
}

async function translate(obj) {
  const body = {
    systemInstruction: { parts: [{ text: STYLE }] },
    contents: [{ role: 'user', parts: [{ text: JSON.stringify(obj, null, 1) }] }],
    generationConfig: { responseMimeType: 'application/json', temperature: 0.2 },
  };
  for (let attempt = 1; attempt <= 4; attempt++) {
    try {
      const r = await fetch(AI_URL(MODEL), { method: 'POST', headers: { 'Content-Type': 'application/json', 'x-goog-api-key': AI_KEY }, body: JSON.stringify(body) });
      const j = await r.json();
      if (j.error) throw new Error(j.error.message);
      const text = j.candidates[0].content.parts.filter((p) => p.text && !p.thought).map((p) => p.text).join('');
      const out = JSON.parse(text);
      const bad = sameShape(obj, out);
      if (bad) throw new Error('shape ' + bad);
      const odd = JSON.stringify(out).match(/[Ѐ-ӿ؀-ۿ一-鿿ঀ-৿]/);
      if (odd) throw new Error('other script: ' + odd[0]);
      const roman = romanHindi(out);
      if (roman) throw new Error('Hindi in Roman letters: ' + roman.slice(0, 50));
      return out;
    } catch (e) {
      console.log(`   retry ${attempt}: ${e.message.slice(0, 120)}`);
      await new Promise((res) => setTimeout(res, 8000 * attempt));
    }
  }
  throw new Error('gave up');
}

// Bump STYLE_VERSION when STYLE changes, so every document is translated again.
const STYLE_VERSION = 2;
const hash = (o) => crypto.createHash('sha1').update(STYLE_VERSION + JSON.stringify(o)).digest('hex').slice(0, 12);

(async () => {
  const mode = process.argv[2];
  const only = process.argv[3]; // optional doc id
  const cache = fs.existsSync(CACHE) ? JSON.parse(fs.readFileSync(CACHE, 'utf8')) : {};
  const t = await token();
  const jobs = [];
  for (const col of ['modules', 'lessons', 'parts']) for (const d of await list(t, col)) if (!only || d.id === only) jobs.push({ col, ...d });

  if (mode === 'translate') {
    const todo = jobs.filter((j) => { const c = cache[`${j.col}/${j.id}`]; return !c || c.src !== hash(source(j.col, j.data)); });
    console.log(`${jobs.length} documents, ${todo.length} to translate`);
    let n = 0;
    const worker = async () => {
      while (todo.length) {
        const j = todo.shift();
        const src = source(j.col, j.data);
        try {
          let hi;
          try { hi = await translate(src); } catch (e) {
            // Big documents sometimes come back as broken JSON: translate them one part (and one list item) at a time.
            console.log(`   splitting ${j.col}/${j.id}`);
            hi = {};
            for (const [k, v] of Object.entries(src)) {
              if (Array.isArray(v) && v.length && typeof v[0] === 'object') {
                hi[k] = [];
                for (const item of v) hi[k].push(await translate(item));
              } else hi[k] = (await translate({ [k]: v }))[k];
            }
          }
          // Put each formula back together: the English formula, then the translated symbol meanings.
          if (j.col === 'lessons') rejoinFormulas(hi.sections, j.data.sections);
          cache[`${j.col}/${j.id}`] = { src: hash(src), hi };
          fs.writeFileSync(CACHE, JSON.stringify(cache, null, 1));
          console.log(`ok ${++n} ${j.col}/${j.id}`);
        } catch (e) { console.log(`FAILED ${j.col}/${j.id}: ${e.message}`); }
      }
    };
    await Promise.all([worker(), worker()]);
  } else if (mode === 'upload') {
    let n = 0;
    for (const j of jobs) {
      const c = cache[`${j.col}/${j.id}`];
      if (!c) { console.log(`no Hindi yet: ${j.col}/${j.id}`); continue; }
      if (c.src !== hash(source(j.col, j.data))) console.log(`note: English changed since translation: ${j.col}/${j.id}`);
      const r = await fetch(`${BASE}/${j.col}/${j.id}?updateMask.fieldPaths=hi`, {
        method: 'PATCH',
        headers: { Authorization: 'Bearer ' + t, 'Content-Type': 'application/json' },
        body: JSON.stringify({ fields: { hi: encode(c.hi) } }),
      });
      if (!r.ok) throw new Error(`${j.col}/${j.id}: ${await r.text()}`);
      n++;
    }
    console.log(`uploaded Hindi for ${n} documents`);
  } else {
    console.log('usage: node tool/translate_hi.js translate|upload [docId]');
  }
})().catch((e) => { console.error(e.message); process.exit(1); });

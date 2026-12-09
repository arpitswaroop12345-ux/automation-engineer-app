// Jobs for the app's Jobs tab (Firestore collection `jobs`). Claude finds them on LinkedIn / Naukri
// and adds them here; the app only shows the post and its link (we are not the recruiter).
//
//   node tool/jobs.js add <jobs.json>     add jobs from a JSON array; a job whose url is already there is skipped
//   node tool/jobs.js list                print the jobs now in the app
//   node tool/jobs.js prune <days>        delete jobs added more than <days> days ago
//
// Each job: {title, company, location, url, category: Automation|SPM|Design|Production|Electrical,
//            expMin, expMax, skills: [], software: [], source: LinkedIn|Naukri, postedOn}
// Uses the Firebase CLI login on this computer (run `firebase login` once).
const fs = require('fs');
const os = require('os');
const path = require('path');

const PROJECT = 'automation-engineer-app';
const BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;

async function token() {
  const store = JSON.parse(fs.readFileSync(path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json'), 'utf8'));
  const refresh = store.tokens && store.tokens.refresh_token;
  if (!refresh) throw new Error('Not logged in to the Firebase CLI. Run: firebase login');
  const api = require(path.join(process.env.APPDATA, 'npm', 'node_modules', 'firebase-tools', 'lib', 'api.js'));
  const r = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      refresh_token: refresh,
      client_id: api.clientId(),
      client_secret: api.clientSecret(),
      grant_type: 'refresh_token',
    }),
  });
  const j = await r.json();
  if (!j.access_token) throw new Error('Token refresh failed: ' + JSON.stringify(j));
  return j.access_token;
}

function plain(v) {
  if (v == null) return null;
  if ('stringValue' in v) return v.stringValue;
  if ('timestampValue' in v) return v.timestampValue;
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return v.doubleValue;
  if ('booleanValue' in v) return v.booleanValue;
  if ('bytesValue' in v) return { bytes: v.bytesValue };
  if ('nullValue' in v) return null;
  if ('arrayValue' in v) return (v.arrayValue.values || []).map(plain);
  if ('mapValue' in v) return Object.fromEntries(Object.entries(v.mapValue.fields || {}).map(([k, x]) => [k, plain(x)]));
  return v;
}


const CATS = ['Automation', 'SPM', 'Design', 'Production', 'Electrical'];

function fsValue(x) {
  if (Array.isArray(x)) return { arrayValue: { values: x.map(fsValue) } };
  if (typeof x === 'number') return { integerValue: String(Math.round(x)) };
  return { stringValue: String(x ?? '') };
}

async function all(t) {
  const rows = [];
  let page = '';
  do {
    const r = await fetch(`${BASE}/jobs?pageSize=300${page ? '&pageToken=' + page : ''}`, { headers: { Authorization: 'Bearer ' + t } });
    const j = await r.json();
    if (j.error) throw new Error(JSON.stringify(j.error));
    for (const d of j.documents || []) {
      rows.push({ id: d.name.split('/').pop(), ...Object.fromEntries(Object.entries(d.fields || {}).map(([k, v]) => [k, plain(v)])) });
    }
    page = j.nextPageToken || '';
  } while (page);
  return rows;
}

const norm = (u) => String(u || '').split('?')[0].replace(/\/+$/, '').toLowerCase();

async function add(file) {
  const t = await token();
  const jobs = JSON.parse(fs.readFileSync(file, 'utf8'));
  const have = new Set((await all(t)).map((j) => norm(j.url)));
  let added = 0, skipped = 0;
  for (const j of jobs) {
    const bad = !j.title || !j.company || !/^https:\/\//.test(j.url || '') || !CATS.includes(j.category);
    if (bad) { console.log('  bad, skipped:', j.title, j.url); skipped++; continue; }
    if (have.has(norm(j.url))) { skipped++; continue; }
    const fields = {};
    for (const k of ['title', 'company', 'location', 'url', 'category', 'expMin', 'expMax', 'skills', 'software', 'source', 'postedOn']) {
      fields[k] = fsValue(j[k] ?? (k.startsWith('exp') ? 0 : ['skills', 'software'].includes(k) ? [] : ''));
    }
    fields.addedAt = { timestampValue: new Date().toISOString() };
    const r = await fetch(`${BASE}/jobs`, { method: 'POST', headers: { Authorization: 'Bearer ' + t, 'Content-Type': 'application/json' }, body: JSON.stringify({ fields }) });
    const res = await r.json();
    if (res.error) throw new Error(JSON.stringify(res.error));
    have.add(norm(j.url));
    added++;
  }
  console.log(`added ${added}, skipped ${skipped}`);
}

async function list() {
  const t = await token();
  const rows = (await all(t)).sort((a, b) => String(b.addedAt).localeCompare(String(a.addedAt)));
  for (const j of rows) console.log(`${String(j.addedAt).slice(0, 16)}  [${j.category}] ${j.title} — ${j.company}, ${j.location}  ${j.url}`);
  console.log(`${rows.length} jobs`);
}

async function prune(days) {
  const t = await token();
  const cut = Date.now() - Number(days) * 86400000;
  let n = 0;
  for (const j of await all(t)) {
    if (j.addedAt && Date.parse(j.addedAt) < cut) {
      await fetch(`${BASE}/jobs/${j.id}`, { method: 'DELETE', headers: { Authorization: 'Bearer ' + t } });
      n++;
    }
  }
  console.log(`deleted ${n}`);
}

const [cmd, arg] = process.argv.slice(2);
(cmd === 'add' ? add(arg) : cmd === 'list' ? list() : cmd === 'prune' ? prune(arg) : Promise.reject(new Error('usage: add <file> | list | prune <days>')))
  .catch((e) => { console.error(e.message); process.exit(1); });

// Review AI-made quiz questions before other learners see them.
//
//   node tool/quizbank.js pending              unapproved questions -> design/quizbank/pending.json (and printed)
//   node tool/quizbank.js approve <id> [...]   share these questions with every learner
//   node tool/quizbank.js reject <id> [...]    delete these questions (wrong answer, off topic, unclear)
//   node tool/quizbank.js due                  for the scheduled review: prints "due" (and records now) when
//                                              questions are waiting and the last review was 4+ hours ago,
//                                              otherwise "skip: ..."
//
// Check every question's marked answer before approving it. Uses the Firebase CLI login on this computer
// (same as tool/feedback.js); nothing is stored in the repo.
const fs = require('fs');
const os = require('os');
const path = require('path');

const PROJECT = 'automation-engineer-app';
const BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;
const OUT = path.join(__dirname, '..', 'design', 'quizbank');

async function token() {
  const store = JSON.parse(fs.readFileSync(path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json'), 'utf8'));
  const refresh = store.tokens && store.tokens.refresh_token;
  if (!refresh) throw new Error('Not logged in to the Firebase CLI. Run: firebase login');
  const api = require(path.join(process.env.APPDATA, 'npm', 'node_modules', 'firebase-tools', 'lib', 'api.js'));
  const r = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ refresh_token: refresh, client_id: api.clientId(), client_secret: api.clientSecret(), grant_type: 'refresh_token' }),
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
  if ('booleanValue' in v) return v.booleanValue;
  if ('arrayValue' in v) return (v.arrayValue.values || []).map(plain);
  return null;
}

async function pending() {
  const t = await token();
  const rows = [];
  let page = '';
  do {
    const r = await fetch(`${BASE}/quizBank?pageSize=300${page ? '&pageToken=' + page : ''}`, { headers: { Authorization: 'Bearer ' + t } });
    const j = await r.json();
    if (j.error) throw new Error(JSON.stringify(j.error));
    for (const d of j.documents || []) {
      const f = Object.fromEntries(Object.entries(d.fields || {}).map(([k, v]) => [k, plain(v)]));
      if (f.approved === true) continue;
      f.id = d.name.split('/').pop();
      rows.push(f);
    }
    page = j.nextPageToken || '';
  } while (page);
  rows.sort((a, b) => String(a.lessonId + a.createdAt).localeCompare(String(b.lessonId + b.createdAt)));
  fs.mkdirSync(OUT, { recursive: true });
  fs.writeFileSync(path.join(OUT, 'pending.json'), JSON.stringify(rows, null, 2));
  for (const f of rows) {
    console.log(`\n${f.id}  [${f.lessonId} · ${f.lang}]\n  Q: ${f.question}`);
    (f.options || []).forEach((o, i) => console.log(`  ${i === f.correct ? '✔' : ' '} ${i + 1}. ${o}`));
    if (f.explanation) console.log(`  Why: ${f.explanation}`);
  }
  console.log(`\n${rows.length} question(s) waiting. Saved in ${path.join(OUT, 'pending.json')}`);
}

const LAST = path.join(__dirname, 'quizbank_last_review.txt');
const HOURS = 4;

async function waiting() {
  const t = await token();
  let n = 0, page = '';
  do {
    const r = await fetch(`${BASE}/quizBank?pageSize=300&mask.fieldPaths=approved${page ? '&pageToken=' + page : ''}`, { headers: { Authorization: 'Bearer ' + t } });
    const j = await r.json();
    if (j.error) throw new Error(JSON.stringify(j.error));
    for (const d of j.documents || []) if (!(d.fields && d.fields.approved && d.fields.approved.booleanValue === true)) n++;
    page = j.nextPageToken || '';
  } while (page);
  return n;
}

async function due() {
  const last = fs.existsSync(LAST) ? Date.parse(fs.readFileSync(LAST, 'utf8').trim()) : NaN;
  const ago = (Date.now() - last) / 3600000;
  if (!Number.isNaN(last) && ago < HOURS) return console.log(`skip: last review ${ago.toFixed(1)}h ago`);
  const n = await waiting();
  if (n === 0) return console.log('skip: no questions waiting');
  fs.writeFileSync(LAST, new Date().toISOString() + '\n');
  console.log(`due: ${n} question(s) waiting`);
}

async function approve(ids) {
  const t = await token();
  for (const id of ids) {
    const r = await fetch(`${BASE}/quizBank/${id}?updateMask.fieldPaths=approved&updateMask.fieldPaths=approvedAt&currentDocument.exists=true`, {
      method: 'PATCH',
      headers: { Authorization: 'Bearer ' + t, 'Content-Type': 'application/json' },
      body: JSON.stringify({ fields: { approved: { booleanValue: true }, approvedAt: { timestampValue: new Date().toISOString() } } }),
    });
    const j = await r.json();
    if (j.error) throw new Error(id + ': ' + JSON.stringify(j.error));
    console.log(`${id} -> approved`);
  }
}

async function reject(ids) {
  const t = await token();
  for (const id of ids) {
    const r = await fetch(`${BASE}/quizBank/${id}`, { method: 'DELETE', headers: { Authorization: 'Bearer ' + t } });
    if (!r.ok) throw new Error(id + ': ' + (await r.text()));
    console.log(`${id} -> deleted`);
  }
}

const [cmd, ...args] = process.argv.slice(2);
const run = cmd === 'due' ? due() : cmd === 'pending' ? pending() : cmd === 'approve' && args.length ? approve(args) : cmd === 'reject' && args.length ? reject(args) : Promise.reject(new Error('Use: due | pending | approve <id...> | reject <id...>'));
run.catch((e) => {
  console.error(e.message);
  process.exit(1);
});

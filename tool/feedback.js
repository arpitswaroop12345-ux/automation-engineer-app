// Pull bug reports and feedback from Firestore for review, and set their status.
//
//   node tool/feedback.js pull            new + checking reports -> design/feedback/<id>.json + <id>.png
//   node tool/feedback.js pull --all      every report
//   node tool/feedback.js set <id> <new|checking|fixed|not-a-bug> ["note"]
//
// Uses the Firebase CLI login on this computer (run `firebase login` once). Nothing is stored in the repo.
const fs = require('fs');
const os = require('os');
const path = require('path');

const PROJECT = 'automation-engineer-app';
const BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;
const OUT = path.join(__dirname, '..', 'design', 'feedback');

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

async function pull(all) {
  const t = await token();
  fs.mkdirSync(OUT, { recursive: true });
  let page = '', n = 0;
  const rows = [];
  do {
    const r = await fetch(`${BASE}/feedback?pageSize=100${page ? '&pageToken=' + page : ''}`, { headers: { Authorization: 'Bearer ' + t } });
    const j = await r.json();
    if (j.error) throw new Error(JSON.stringify(j.error));
    for (const d of j.documents || []) {
      const id = d.name.split('/').pop();
      const f = Object.fromEntries(Object.entries(d.fields || {}).map(([k, v]) => [k, plain(v)]));
      if (!all && !['new', 'checking'].includes(f.status)) continue;
      if (f.shot && f.shot.bytes) {
        fs.writeFileSync(path.join(OUT, id + '.png'), Buffer.from(f.shot.bytes, 'base64'));
        f.shot = id + '.png';
      }
      f.id = id;
      fs.writeFileSync(path.join(OUT, id + '.json'), JSON.stringify(f, null, 2));
      rows.push(f);
      n++;
    }
    page = j.nextPageToken || '';
  } while (page);
  rows.sort((a, b) => String(a.createdAt).localeCompare(String(b.createdAt)));
  for (const f of rows) {
    console.log(`\n[${f.status}] ${f.type}  ${f.id}  ${f.createdAt}  ${f.email}\n  screen: ${f.screen}\n  ${String(f.text).replace(/\n/g, '\n  ')}`);
  }
  console.log(`\n${n} report(s) saved in ${OUT}`);
}

async function set(id, status, note) {
  if (!['new', 'checking', 'fixed', 'not-a-bug'].includes(status)) throw new Error('Bad status ' + status);
  const t = await token();
  const fields = { status: { stringValue: status }, reviewedAt: { timestampValue: new Date().toISOString() } };
  if (note != null) fields.adminNote = { stringValue: note };
  const mask = Object.keys(fields).map((k) => 'updateMask.fieldPaths=' + k).join('&');
  const r = await fetch(`${BASE}/feedback/${id}?${mask}&currentDocument.exists=true`, {
    method: 'PATCH',
    headers: { Authorization: 'Bearer ' + t, 'Content-Type': 'application/json' },
    body: JSON.stringify({ fields }),
  });
  const j = await r.json();
  if (j.error) throw new Error(JSON.stringify(j.error));
  console.log(`${id} -> ${status}`);
}

const [cmd, ...args] = process.argv.slice(2);
(cmd === 'pull' ? pull(args.includes('--all')) : cmd === 'set' ? set(args[0], args[1], args[2]) : Promise.reject(new Error('Use: pull [--all] | set <id> <status> [note]')))
  .catch((e) => {
    console.error(e.message);
    process.exit(1);
  });

// Interview prep content for "Prepare for this job" and Home → Interview prep.
//
//   node tool/prep.js roles                 upload tool/prep/roles/*.json to Firestore config/prep_<id>
//   node tool/prep.js companies <file.json> add company research to the matching jobs (field `prep`)
//   node tool/prep.js missing               list the companies of jobs that have no company research yet
//
// Company file: { "<company name as in the job>": { about, whyUs, focus: [], rounds: [], reported: [{q, a, t}],
//                 sources: [], agency: true|false, role: "<role id, optional>" }, ... }
// A company entry is applied to every job whose company name starts with that name (case-insensitive).
// Only write what was found in a source; leave a field out when nothing was found.
// Uses the Firebase CLI login on this computer (run `firebase login` once).
const fs = require('fs');
const os = require('os');
const path = require('path');

const PROJECT = 'automation-engineer-app';
const BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;

async function token() {
  const store = JSON.parse(fs.readFileSync(path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json'), 'utf8'));
  const api = require(path.join(process.env.APPDATA, 'npm', 'node_modules', 'firebase-tools', 'lib', 'api.js'));
  const r = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ refresh_token: store.tokens.refresh_token, client_id: api.clientId(), client_secret: api.clientSecret(), grant_type: 'refresh_token' }),
  });
  const j = await r.json();
  if (!j.access_token) throw new Error('Token refresh failed: ' + JSON.stringify(j));
  return j.access_token;
}

function val(x) {
  if (Array.isArray(x)) return { arrayValue: { values: x.map(val) } };
  if (typeof x === 'boolean') return { booleanValue: x };
  if (typeof x === 'number') return Number.isInteger(x) ? { integerValue: String(x) } : { doubleValue: x };
  if (x && typeof x === 'object') return { mapValue: { fields: Object.fromEntries(Object.entries(x).map(([k, v]) => [k, val(v)])) } };
  return { stringValue: String(x ?? '') };
}

async function patch(t, doc, fields, mask) {
  const q = mask ? '?' + mask.map((m) => 'updateMask.fieldPaths=' + encodeURIComponent(m)).join('&') : '';
  const r = await fetch(`${BASE}/${doc}${q}`, {
    method: 'PATCH',
    headers: { Authorization: 'Bearer ' + t, 'Content-Type': 'application/json' },
    body: JSON.stringify({ fields: Object.fromEntries(Object.entries(fields).map(([k, v]) => [k, val(v)])) }),
  });
  if (!r.ok) throw new Error(`${doc}: ${r.status} ${await r.text()}`);
}

async function jobs(t) {
  const rows = [];
  let page = '';
  do {
    const r = await (await fetch(`${BASE}/jobs?pageSize=300${page ? '&pageToken=' + page : ''}`, { headers: { Authorization: 'Bearer ' + t } })).json();
    for (const d of r.documents || []) {
      const f = d.fields || {};
      rows.push({ id: d.name.split('/').pop(), company: f.company?.stringValue || '', title: f.title?.stringValue || '', hasPrep: !!f.prep });
    }
    page = r.nextPageToken || '';
  } while (page);
  return rows;
}

const norm = (s) => s.toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim();

(async () => {
  const [cmd, file] = process.argv.slice(2);
  const t = await token();
  if (cmd === 'roles') {
    const dir = path.join(__dirname, 'prep', 'roles');
    for (const f of fs.readdirSync(dir).filter((x) => x.endsWith('.json'))) {
      const role = JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8'));
      const { id, ...rest } = role;
      await patch(t, `config/prep_${id}`, { ...rest, updated: new Date().toISOString() });
      console.log(`config/prep_${id}: ${role.qs.length} questions`);
    }
  } else if (cmd === 'companies') {
    const data = JSON.parse(fs.readFileSync(file, 'utf8'));
    const all = await jobs(t);
    let n = 0;
    for (const [name, prep] of Object.entries(data)) {
      const hits = all.filter((j) => norm(j.company).startsWith(norm(name)));
      if (!hits.length) console.log(`no job for "${name}"`);
      for (const j of hits) {
        await patch(t, `jobs/${j.id}`, { prep }, ['prep']);
        n++;
      }
    }
    console.log(`${n} jobs updated`);
  } else if (cmd === 'missing') {
    const all = await jobs(t);
    const miss = [...new Set(all.filter((j) => !j.hasPrep).map((j) => j.company))].sort();
    console.log(miss.join('\n'));
    console.log(`${miss.length} companies without research (${all.filter((j) => !j.hasPrep).length} jobs)`);
  } else {
    console.log('usage: node tool/prep.js roles | companies <file.json> | missing');
  }
})().catch((e) => {
  console.error(e.message);
  process.exit(1);
});

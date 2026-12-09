// Read-only: counts the learning content stored in Firestore (modules, lessons, parts) and lists
// which lesson ids are there, so we can compare with the built-in content.
//   node tool/content_count.js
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
  return (await r.json()).access_token;
}

(async () => {
  const t = await token();
  for (const col of ['modules', 'lessons', 'parts']) {
    const ids = [];
    let page = '';
    do {
      const r = await fetch(`${BASE}/${col}?pageSize=300&mask.fieldPaths=updatedAt${page ? '&pageToken=' + page : ''}`, { headers: { Authorization: 'Bearer ' + t } });
      const j = await r.json();
      if (j.error) throw new Error(JSON.stringify(j.error));
      for (const d of j.documents || []) ids.push(d.name.split('/').pop() + '@' + ((d.fields && d.fields.updatedAt && d.fields.updatedAt.timestampValue) || '?').slice(0, 16));
      page = j.nextPageToken || '';
    } while (page);
    console.log(`${col}: ${ids.length}`);
    if (col !== 'parts') console.log('  ' + ids.sort().join(' '));
  }
})().catch((e) => { console.error(e.message); process.exit(1); });

// Decides whether the jobs update should run now, so it does not depend on fixed times.
//   node tool/jobs_due.js        prints "due" (and records now as the start of a run) or "skip: last run Xh ago"
//   node tool/jobs_due.js status prints the time of the last run, changes nothing
// The last run time is kept in tool/jobs_last_run.txt (ISO time). A run is due when the last one
// started HOURS or more ago, or there is no record yet.
const fs = require('fs');
const path = require('path');

const HOURS = 4.5;
const FILE = path.join(__dirname, 'jobs_last_run.txt');

const last = fs.existsSync(FILE) ? Date.parse(fs.readFileSync(FILE, 'utf8').trim()) : NaN;
const ago = (Date.now() - last) / 3600000;

if (process.argv[2] === 'status') {
  console.log(Number.isNaN(last) ? 'no run yet' : `last run ${new Date(last).toLocaleString('en-IN')} (${ago.toFixed(1)}h ago)`);
} else if (Number.isNaN(last) || ago >= HOURS) {
  fs.writeFileSync(FILE, new Date().toISOString() + '\n');
  console.log('due');
} else {
  console.log(`skip: last run ${ago.toFixed(1)}h ago`);
}

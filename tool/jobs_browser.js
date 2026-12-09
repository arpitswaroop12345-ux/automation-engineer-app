// Collects fresh job posts from LinkedIn's public (signed-out) job search, for tool/jobs.js add.
// Run it inside a browser tab that is open on https://www.linkedin.com/jobs/search (same origin),
// e.g. with the Claude browser's javascript tool. It starts in the background and fills:
//   window.__jobsDone  true when finished
//   window.__jobsOut   array of jobs in the format tool/jobs.js add expects
//   window.__jobsLog   progress notes
// Only jobs whose own page could be read are kept; experience comes from the post text
// ("3-5 years") or LinkedIn's seniority level; skills/software are words found in the post.
(() => {
  window.__jobsDone = false; window.__jobsOut = []; window.__jobsLog = [];
  const SEARCH = [
    ['Automation', 'PLC automation engineer', null],
    ['Automation', 'automation engineer', null],
    ['SPM', 'special purpose machine design', /spm|special purpose|machine design|machine designer|fixture|jig|automation design/i],
    ['SPM', 'fixture design engineer', /fixture|jig|tool/i],
    ['Design', 'mechanical design engineer', /design/i],
    ['Production', 'production engineer', /production|manufacturing|process|industrial/i],
    ['Electrical', 'electrical maintenance engineer', /electric|maintenance|reliability/i],
    ['Automation', 'PLC programmer', /plc|programmer|automation|controls/i],
    ['Production', 'CNC programmer', /cnc|vmc|hmc|machin|programmer|operator|turner/i],
    ['Production', 'VMC operator', /cnc|vmc|hmc|machin|programmer|operator|turner/i],
  ];
  // Set window.__jobsOnly = ['PLC programmer', ...] before running to do only those searches.
  const ONLY = window.__jobsOnly;
  const PER_SEARCH = 6;
  const SK = ['PLC', 'SCADA', 'HMI', 'DCS', 'VFD', 'Robot', 'Servo', 'Pneumatic', 'Hydraulic', 'Commissioning', 'Maintenance', 'GD&T', 'Sheet metal', 'Tolerance', 'Kaizen', 'Six Sigma', 'Welding', 'Machining', 'Jigs', 'Fixtures', 'Panel', 'Motor', 'Transformer', 'Switchgear', 'Troubleshooting', 'Wiring', 'Instrumentation', 'Automation', 'DFMEA', 'Injection moulding', 'CNC', 'VMC', 'HMC', 'G-code', 'Turning', 'Milling'];
  const SW = ['Siemens', 'TIA Portal', 'Rockwell', 'Allen-Bradley', 'Studio 5000', 'Mitsubishi', 'Omron', 'Delta', 'Schneider', 'Beckhoff', 'WinCC', 'DeltaV', 'SolidWorks', 'AutoCAD', 'CATIA', 'Creo', 'NX', 'Inventor', 'ANSYS', 'EPLAN', 'SAP', 'ETAP', 'Fusion 360', 'Fanuc', 'Mastercam'];
  const has = (t, w) => new RegExp('(^|[^A-Za-z])' + w.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '([^A-Za-z]|$)', 'i').test(t);
  const wait = (ms) => new Promise((s) => setTimeout(s, ms));
  const get = async (url) => {
    let r = await fetch(url);
    if (r.status === 429) { await wait(8000); r = await fetch(url); }
    return r.status === 200 ? new DOMParser().parseFromString(await r.text(), 'text/html') : null;
  };
  const exp = (years, sen, title) => {
    if (years && years[0] <= 15 && (years[0] || years[1])) {
      let [a, b] = years; if (b > 25) b = 0; if (b && b < a) [a, b] = [b, a]; return [a, b];
    }
    if (sen === 'Entry level') return [0, 2];
    if (sen === 'Associate') return [1, 4];
    if (sen === 'Mid-Senior level') return [5, 0];
    if (/\b(senior|sr\.?|lead|deputy|manager)\b/i.test(title)) return [5, 0];
    return null;
  };
  (async () => {
    const seen = new Set();
    for (const [cat, q, keep] of SEARCH.filter((x) => !ONLY || ONLY.includes(x[1]))) {
      const d = await get(`/jobs-guest/jobs/api/seeMoreJobPostings/search?keywords=${encodeURIComponent(q)}&location=India&f_TPR=r86400&start=0`)
        || await get(`/jobs-guest/jobs/api/seeMoreJobPostings/search?keywords=${encodeURIComponent(q)}&location=India&f_TPR=r604800&start=0`);
      if (!d) { window.__jobsLog.push('search failed: ' + q); continue; }
      let n = 0;
      for (const c of d.querySelectorAll('.base-card')) {
        if (n >= PER_SEARCH) break;
        const u = (c.querySelector('a.base-card__full-link') || c.querySelector('a'))?.href?.split('?')[0];
        const id = u?.match(/\/jobs\/view\/.*?(\d+)$/)?.[1];
        const title = c.querySelector('.base-search-card__title')?.textContent.trim() || '';
        if (!id || seen.has(id) || (keep && !keep.test(title))) continue;
        seen.add(id);
        const p = await get('/jobs-guest/jobs/api/jobPosting/' + id);
        await wait(1500);
        if (!p || /No longer accepting applications/i.test(p.body.textContent)) continue;
        const desc = p.querySelector('.show-more-less-html__markup')?.textContent || '';
        const crit = {};
        p.querySelectorAll('.description__job-criteria-item').forEach((li) => { crit[li.querySelector('h3')?.textContent.trim()] = li.querySelector('span')?.textContent.trim(); });
        const m = desc.match(/(\d{1,2})\s*(?:\+\s*)?(?:-|–|to)\s*(\d{1,2})\s*\+?\s*(?:yrs|years)/i);
        const m2 = desc.match(/(\d{1,2})\s*\+?\s*(?:yrs|years)/i);
        const e = exp(m ? [+m[1], +m[2]] : m2 ? [+m2[1], 0] : null, crit['Seniority level'], title);
        if (!e) continue;
        const text = desc + ' ' + title;
        window.__jobsOut.push({
          title,
          company: c.querySelector('.base-search-card__subtitle')?.textContent.trim() || '',
          location: (c.querySelector('.job-search-card__location')?.textContent.trim() || '').replace(', India', '').replace(' Division', ''),
          url: u.replace('https://www.linkedin.com', 'https://in.linkedin.com'),
          category: cat,
          expMin: e[0], expMax: e[1],
          skills: SK.filter((w) => has(text, w)).slice(0, 6),
          software: SW.filter((w) => has(text, w)).slice(0, 5),
          source: 'LinkedIn',
          postedOn: c.querySelector('time')?.getAttribute('datetime') || '',
        });
        n++;
      }
      window.__jobsLog.push(`${q}: ${n}`);
      await wait(2500);
    }
    window.__jobsDone = true;
  })();
  return 'started';
})();

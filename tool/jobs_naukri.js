// Reads the job cards on a Naukri search page that is open in the browser (no API calls) and
// returns them as a JSON string in the format tool/jobs.js add expects.
// Before running it, set window.__nkCat to the category (Automation|SPM|Design|Production|Electrical).
// Open one search page per category, e.g.
//   Automation  https://www.naukri.com/plc-automation-engineer-jobs?jobAge=3
//   SPM         https://www.naukri.com/spm-design-engineer-jobs?jobAge=3   and  .../fixture-design-engineer-jobs?jobAge=3
//   Design      https://www.naukri.com/mechanical-design-engineer-jobs?jobAge=3
//   Production  https://www.naukri.com/production-engineer-jobs?jobAge=3, .../cnc-programmer-jobs, .../vmc-operator-jobs
//   Automation  https://www.naukri.com/plc-programmer-jobs?jobAge=3
//   Electrical  https://www.naukri.com/electrical-maintenance-engineer-jobs?jobAge=3
// Cards whose title does not fit the category (software testing, sales, ...) are dropped.
(() => {
  const cat = window.__nkCat || 'Automation';
  const KEEP = {
    Automation: /plc|scada|automation|controls?|commissioning|instrumentation|robot/i,
    SPM: /spm|special purpose|machine design|fixture|jig|tool design|automation design/i,
    Design: /design/i,
    Production: /production|manufacturing|process|industrial engineer|shop ?floor|cnc|vmc|hmc|machinist|turner|operator|programmer/i,
    Electrical: /electric|maintenance|substation|switchgear|power/i,
  }[cat];
  const DROP = /test(ing)?\b|qa\b|qe\b|infrastructure|devops|software|developer|sales|marketing|selenium|java|python|data |cloud|sap |ui\/ux|graphic|civil|interior|fashion|architect|computer|back office|bpo|call cent|forklift|crane operator|driver/i;
  const SW = ['Siemens', 'TIA Portal', 'Rockwell', 'Allen-Bradley', 'Mitsubishi', 'Omron', 'Delta', 'Schneider', 'Beckhoff', 'WinCC', 'SolidWorks', 'AutoCAD', 'CATIA', 'Creo', 'NX', 'Inventor', 'ANSYS', 'EPLAN', 'SAP', 'ETAP', 'Fusion 360'];
  const day = (s) => {
    const d = new Date();
    const m = /(\d+)\+?\s*day/i.exec(s || '');
    if (m) d.setDate(d.getDate() - +m[1]);
    return d.toISOString().slice(0, 10);
  };
  const out = [];
  for (const c of document.querySelectorAll('.srp-jobtuple-wrapper')) {
    const a = c.querySelector('a.title');
    const title = a?.textContent.trim() || '';
    const company = c.querySelector('.comp-name')?.textContent.trim() || '';
    if (!a || !KEEP.test(title) || DROP.test(title) || /training|academy|institute|placement/i.test(company)) continue;
    const exp = /(\d+)\s*-\s*(\d+)\s*Yrs/i.exec(c.querySelector('.expwdth')?.textContent || '');
    if (!exp) continue;
    const tags = [...c.querySelectorAll('.tags-gt li, ul.tags li')].map((l) => l.textContent.trim()).filter(Boolean);
    const sw = SW.filter((w) => tags.some((t) => t.toLowerCase().includes(w.toLowerCase())));
    out.push({
      title,
      company,
      location: (c.querySelector('.locWdth')?.textContent.trim() || '').split(',').slice(0, 2).join(',').trim(),
      url: a.href.split('?')[0],
      category: cat,
      expMin: +exp[1],
      expMax: +exp[2] > 25 ? 0 : +exp[2],
      skills: tags.filter((t) => !sw.some((w) => t.toLowerCase().includes(w.toLowerCase())) && t.length < 25 && !/hindi|english|tamil|marathi|kannada|telugu/i.test(t)).slice(0, 6),
      software: sw.slice(0, 5),
      source: 'Naukri',
      postedOn: day(c.querySelector('.job-post-day')?.textContent),
    });
  }
  return JSON.stringify(out);
})();

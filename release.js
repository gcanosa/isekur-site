// The newest iSekur release (SekurIRCd's page uses this too): its tag in the badge, its files in the download links and commands. A file's name has its version in it, so the
// pages name one release's (they work without this too): the same file of the newest one is the one whose name ends the same
fetch('https://api.github.com/repos/gcanosa/iSekur/releases/latest').then(r => r.ok && r.json()).then(j => {
  if (!j || !/^v[\w.-]+$/.test(j.tag_name)) return;
  const ver = document.getElementById('ver');
  if (ver) ver.textContent = j.tag_name + ' is out';
  const files = j.assets.map(a => a.name).filter(n => /^isekur-[\w.-]+$/.test(n));
  const newest = f => { const end = f.match(/-(\w+-\w+|src)\.(tar\.gz|zip)$/); return end && files.find(n => n.endsWith(end[0])); };
  document.querySelectorAll('a[href*="/iSekur/releases/download/v"]').forEach(a => {
    const f = newest(a.href.split('/').pop());
    if (f) a.href = 'https://github.com/gcanosa/iSekur/releases/download/' + j.tag_name + '/' + f;
  });
  document.querySelectorAll('pre').forEach(p => {
    const m = p.textContent.match(/releases\/download\/(v[\w.-]+)\/(isekur-[\w.-]+)\.tar\.gz/), f = m && newest(m[2] + '.tar.gz');
    if (!f) return;
    const w = document.createTreeWalker(p, NodeFilter.SHOW_TEXT);  // the texts only: there may be a copy button in there
    while (w.nextNode()) w.currentNode.data = w.currentNode.data.replaceAll(m[1] + '/', j.tag_name + '/').replaceAll(m[2], f.slice(0, -'.tar.gz'.length));
  });
}).catch(() => {});

#!/usr/bin/env node
/* Carte du code : sections, sous-sections et fonctions de index.html, revision.html et inscription.html,
   pour s'orienter sans relire tout le fichier (index.html fait plus de 25 000 lignes).
   node outils/carte.cjs          → régénère docs/CARTE.md
   node outils/carte.cjs --check  → échoue si docs/CARTE.md n'est plus à jour (vérifié par GitHub à chaque envoi) */
const fs = require('fs'), path = require('path');
const ROOT = path.join(__dirname, '..'), OUT = path.join(ROOT, 'docs', 'CARTE.md'), FILES = ['index.html', 'revision.html', 'inscription.html'];
const BAR = /^\s*(?:\/\/|\/\*)\s*[═=]{6,}\s*(?:\*\/)?\s*$/;                                   // // ══════  (titre sur la ligne suivante)
const SEC1 = /^\s*(?:\/\/|\/\*)\s*[═=]{3,}\s*(.+?)\s*[═=]{3,}\s*(?:\*\/)?\s*$/;               // // ═══ TITRE ═══
const SUB = /^\s*(?:\/\/|\/\*)\s*(?:─{2,}|-{3,})\s*(.+?)\s*(?:─{2,}|-{3,})\s*(?:\*\/)?\s*$/;   // // ── titre ──   /* ---- titre ---- */
const FN = /^\s{0,4}(?:async\s+)?function\s+([\w$]+)\s*\(|^\s{0,2}(?:const|let|var)\s+([\w$]+)\s*=\s*(?:async\s+)?(?:function\b|\([^)]*\)\s*=>|[\w$]+\s*=>)/;
const clean = t => t.replace(/^\s*(?:\/\/|\/?\*+)\s*/, '').replace(/\s*\*\/\s*$/, '').trim();
function carteDe(file){
  const L = fs.readFileSync(path.join(ROOT, file), 'utf8').split('\n'), secs = [];
  let cur = { titre: 'Début du fichier (HTML et CSS)', ligne: 1, subs: [], fns: [] }; secs.push(cur);
  for (let i = 0; i < L.length; i++){
    const l = L[i];
    if (BAR.test(l)){ const nx = L[i + 1] || '', t = clean(nx); /* titre = ligne de commentaire juste après la barre ; la barre de fermeture est sautée */
      if ((/^\s*\/\*/.test(l) || /^\s*(?:\/\/|\*)/.test(nx)) && !BAR.test(nx) && /[A-Za-zÀ-ÿ]/.test(t)){ cur = { titre: t.slice(0, 120), ligne: i + 2, subs: [], fns: [] }; secs.push(cur); i += BAR.test(L[i + 2] || '') ? 2 : 1; } continue; }
    let m = SEC1.exec(l); if (m){ cur = { titre: m[1].slice(0, 120), ligne: i + 1, subs: [], fns: [] }; secs.push(cur); continue; }
    m = SUB.exec(l); if (m){ cur.subs.push(m[1].slice(0, 110)); continue; }
    m = FN.exec(l); if (m) cur.fns.push(m[1] || m[2]);
  }
  return secs.filter(s => s.subs.length || s.fns.length || s.ligne > 1);
}
function build(){
  let md = '# Carte du code\n\n_Générée par `node outils/carte.cjs`, ne pas modifier à la main. Numéros de ligne : début de chaque section._\n';
  FILES.forEach(f => { const S = carteDe(f), n = S.reduce((a, s) => a + s.fns.length, 0);
    md += `\n# ${f} : ${S.length} sections, ${n} fonctions\n\n` + S.map(s => `## ${s.titre} · ligne ${s.ligne}\n` + s.subs.map(x => `- ${x}\n`).join('') + (s.fns.length ? `\nFonctions : ${s.fns.map(x => '`' + x + '`').join(', ')}\n` : '')).join('\n'); });
  return md;
}
if (require.main === module){
  const md = build();
  if (process.argv.includes('--check')){
    if ((fs.existsSync(OUT) ? fs.readFileSync(OUT, 'utf8') : '') !== md){ console.error('docs/CARTE.md n’est plus à jour : lance « node outils/carte.cjs »'); process.exit(1); }
    console.log('Carte du code à jour');
  } else { fs.writeFileSync(OUT, md); console.log('docs/CARTE.md écrit'); }
}
module.exports = { build, OUT };

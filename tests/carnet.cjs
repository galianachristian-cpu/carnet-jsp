// Vérifie le Carnet JSP comme le ferait une famille ou le chef, dans un vrai navigateur, avec un faux serveur
// et des personnes inventées (voir faux-serveur.cjs). La vraie base n'est jamais contactée.
// Lancer : node tests/carnet.cjs            (tout)
//          node tests/carnet.cjs connexion  (seulement les essais dont le titre contient ce mot)
const F = require('./faux-serveur.cjs');
const essais = [], essai = (titre, f, options) => essais.push({ titre, f, options });
const verifier = (ok, message) => { if (!ok) throw new Error(message); };
const contient = (texte, attendu, ou) => verifier(texte.includes(attendu), `« ${attendu} » introuvable ${ou || ''} : ${texte.replace(/\s+/g, ' ').slice(0, 300)}`);

let navigateur, site;
const FAMILLE = ['famille.essai', F.MDP.famille], CHEF = ['chef.essai', F.MDP.chef], ANIM = ['anim.essai', F.MDP.anim];

async function saisirConnexion(page, [login, mdp]) {
  await page.fill('#loginUser', login); await page.fill('#loginPass', mdp); await page.click('#btnLogin');
}
async function connecter(page, compte) {
  await saisirConnexion(page, compte);
  await page.waitForSelector('#app', { state: 'visible' }).catch(async () => {
    throw new Error('connexion impossible, message affiché : « ' + (await page.textContent('#loginError')) + ' »');
  });
  await synchro(page);
}
// Attend que tout soit envoyé au serveur
const synchro = page => page.waitForFunction(() => !saveEnCours && !saveEnAttente && /^Synchronisé/.test(document.getElementById('sync-cloud-label').textContent));
const contenu = page => page.innerText('#content');
const aller = async (page, sec) => { await page.evaluate(s => showSection(s), sec); return contenu(page); };
const attendreErreur = async page => { await page.waitForSelector('#loginError:not(.hidden)'); return page.textContent('#loginError'); };
const memoireLocale = page => page.evaluate(() => JSON.stringify({ ...localStorage }));

/* ───────── Connexion ───────── */
essai('connexion : famille, téléphone neuf', async ({ a }) => {
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE);
  const t = await contenu(page);
  contient(t, 'Zoé Exemple', 'sur l’accueil'); contient(t, 'Séance à venir', 'sur l’accueil');
});
// La panne du 18 octobre 2026 : l'appli s'arrêtait au démarrage dès qu'une copie du carnet existait sur l'appareil
essai('connexion : famille, appareil qui a déjà servi', async ({ a }) => {
  let page = await a.ouvrir(site.url); await connecter(page, FAMILLE);
  verifier((await memoireLocale(page)).includes('carnet_jsp_v5'), 'aucune copie locale après la première connexion : l’essai ne vérifie plus rien');
  await page.close();
  page = await a.ouvrir(site.url); await connecter(page, FAMILLE);
  contient(await contenu(page), 'Zoé Exemple', 'à la deuxième ouverture');
});
essai('connexion : famille, appareil avec une copie d’une très ancienne version', async ({ a }) => {
  const vide = await a.ouvrir(site.url + 'manifest.json');
  await vide.evaluate(d => localStorage.setItem('carnet_jsp_v5', JSON.stringify(d)), F.vieilleCopieLocale()); await vide.close();
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE);
  contient(await contenu(page), 'Zoé Exemple', 'sur l’accueil');
});
essai('connexion : copie du téléphone abîmée, le carnet s’ouvre quand même', async ({ a }) => {
  for (const abimee of ['{"jsps":[{"id":1', 'null', '[]', '{"jsps":"x","absences":{}}']) {
    const vide = await a.ouvrir(site.url + 'manifest.json'); await vide.evaluate(t => localStorage.setItem('carnet_jsp_v5', t), abimee); await vide.close();
    const page = await a.ouvrir(site.url); await connecter(page, FAMILLE).catch(e => { throw new Error('copie « ' + abimee + ' » : ' + e.message); });
    contient(await contenu(page), 'Zoé Exemple', 'sur l’accueil');
    verifier((JSON.parse(await page.evaluate(() => localStorage.getItem('carnet_jsp_v5'))).jsps || []).length === 1, 'la copie abîmée n’a pas été remplacée'); await page.close();
  }
});
essai('connexion : le chef, appareil neuf puis déjà servi', async ({ a }) => {
  for (let i = 0; i < 2; i++) {
    const page = await a.ouvrir(site.url); await connecter(page, CHEF);
    verifier(await page.isVisible('#content .stat-card') || (await contenu(page)).length > 200, 'tableau de bord vide'); await page.close();
  }
});
essai('connexion : déconnexion, puis une autre famille sur le même téléphone', async ({ a }) => {
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE);
  await page.evaluate(() => doLogout()); await page.waitForSelector('#loginWrap', { state: 'visible' });
  await connecter(page, ['autre.essai', F.MDP.autre]);
  const t = await contenu(page); contient(t, 'Léo Modèle', 'sur l’accueil'); verifier(!t.includes('Zoé'), 'la deuxième famille voit l’enfant de la première');
});
essai('connexion : mauvais mot de passe, puis le bon', async ({ a }) => {
  const page = await a.ouvrir(site.url); await saisirConnexion(page, ['famille.essai', 'faux']);
  contient(await attendreErreur(page), 'incorrect'); await connecter(page, FAMILLE);
});
essai('connexion : compte bloqué et panne de réseau expliqués', async ({ a, s }) => {
  const page = await a.ouvrir(site.url);
  s.bloque = true; await saisirConnexion(page, FAMILLE); contient(await attendreErreur(page), '15 minutes');
  s.bloque = false; s.panne = true; await page.click('#btnLogin');
  await page.waitForFunction(() => /Pas de réseau/.test(document.getElementById('loginError').textContent));
  s.panne = false; await connecter(page, FAMILLE); // le bouton doit rester utilisable après un échec
});
essai('connexion : nouveau mot de passe obligatoire', async ({ a, s }) => {
  s.aChanger = ['famille.essai']; const page = await a.ouvrir(site.url); await saisirConnexion(page, FAMILLE);
  await page.fill('#nm_nouveau', 'court'); await page.fill('#nm_confirm', 'court'); await page.click('#nm_valider');
  contient(await page.textContent('#nm_erreur'), '8 caractères');
  await page.fill('#nm_nouveau', 'nouveau-essai-02'); await page.fill('#nm_confirm', 'nouveau-essai-02'); await page.click('#nm_valider');
  await page.waitForSelector('#app', { state: 'visible' }); contient(await contenu(page), 'Zoé Exemple', 'après le changement');
});
essai('connexion : aucun mot de passe gardé sur l’appareil', async ({ a }) => {
  for (const c of [FAMILLE, CHEF]) {
    const page = await a.ouvrir(site.url); await connecter(page, c);
    await page.waitForFunction(() => localStorage.getItem('carnet_acces_hors_ligne'));
    const m = await memoireLocale(page); Object.values(F.MDP).forEach(p => verifier(!m.includes(p), 'mot de passe trouvé en clair dans la mémoire du téléphone')); await page.close();
  }
});

/* ───────── Familles ───────── */
essai('famille : chaque page du menu s’ouvre avec les infos de son enfant', async ({ a }) => {
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE);
  const attendu = { 'parent-accueil': 'Zoé', 'parent-absences': 'Motif absence Zoé', 'parent-retards': 'Motif retard Zoé', 'parent-comportement': 'Description comportement Zoé',
    'parent-resultats': 'Matière Zoé', 'parent-course': 'Zoé', 'parent-questionnaires': '', 'parent-cours': '', 'parent-planning': 'Séance à venir', 'parent-bilan': 'Zoé',
    'parent-messages': 'Message à tous', organigramme: '', reglement: 'Zoé Exemple', 'parent-mdp': 'Nouveau mot de passe' };
  const menu = await page.$$eval('#sidebarParent .nav-item', els => els.map(e => /'([^']+)'/.exec(e.getAttribute('onclick'))[1]));
  const oubli = menu.filter(x => !(x in attendu)); verifier(!oubli.length, 'nouvelle page famille sans essai, à ajouter ici : ' + oubli.join(', '));
  for (const sec of menu) {
    const t = await aller(page, sec); verifier(t.trim().length > 20, 'page vide : ' + sec); contient(t, attendu[sec], 'dans ' + sec);
    verifier(!/undefined|NaN|\[object Object\]/.test(t), 'texte cassé dans ' + sec + ' : ' + t.replace(/\s+/g, ' ').slice(0, 300)); verifier(!t.includes('Léo'), 'un autre jeune apparaît dans ' + sec);
  }
});
essai('famille : les pages s’ouvrent aussi pour un jeune qui vient d’arriver (rien de saisi)', async ({ a, s }) => {
  ['absences', 'retards', 'comportements', 'resultats', 'planning', 'messages'].forEach(k => { s.carnet[k] = []; });
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE);
  for (const sec of await page.$$eval('#sidebarParent .nav-item', els => els.map(e => /'([^']+)'/.exec(e.getAttribute('onclick'))[1]))) {
    const t = await aller(page, sec); verifier(t.trim().length > 20 && !/undefined|NaN/.test(t), 'page vide ou cassée : ' + sec);
  }
});
essai('famille : prévenir d’une absence', async ({ a, s }) => {
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE); await aller(page, 'parent-absences');
  await page.click('text=Prévenir d\'une absence'); await page.fill('#da_date', '2027-01-17'); await page.selectOption('#da_motif', 'Événement familial important');
  await page.click('#da_btn'); contient(await page.textContent('#notif-toast'), 'case de confirmation'); verifier(!s.carnet.demandesAbsence.length, 'demande partie sans confirmation');
  await page.check('#da_ok'); await page.click('#da_btn'); await page.waitForSelector('#modalBg', { state: 'hidden' });
  const d = s.carnet.demandesAbsence; verifier(d.length === 1 && d[0].jspId === 1 && d[0].date === '2027-01-17' && d[0].statut === 'en_attente', 'demande mal enregistrée : ' + JSON.stringify(d));
  contient(await contenu(page), 'En attente de confirmation', 'dans la page Absences');
  await page.click('text=Prévenir d\'une absence'); await page.fill('#da_date', '2027-01-17'); await page.selectOption('#da_motif', 'Événement familial important'); await page.check('#da_ok'); await page.click('#da_btn');
  await page.waitForSelector('#modalBg', { state: 'hidden' }); verifier(s.carnet.demandesAbsence.length === 1, 'la même absence a été envoyée deux fois');
});
essai('famille : absence pour maladie sans certificat, signalée comme telle', async ({ a, s }) => {
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE); await aller(page, 'parent-absences');
  await page.click('text=Prévenir d\'une absence'); await page.fill('#da_date', '2027-01-17'); await page.selectOption('#da_motif', 'Maladie / blessure'); await page.check('#da_ok'); await page.click('#da_btn');
  await page.waitForSelector('#modalBg', { state: 'hidden' });
  verifier(a.dialogues.some(d => /NON excusée/.test(d)), 'la famille n’est pas prévenue'); verifier(s.carnet.demandesAbsence[0].certificatRequis === true, 'certificat non demandé');
  contient(await contenu(page), 'Certificat médical manquant');
});
essai('famille : absence envoyée sans réseau, message clair puis nouvel essai', async ({ a, s }) => {
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE); await aller(page, 'parent-absences');
  await page.click('text=Prévenir d\'une absence'); await page.fill('#da_date', '2027-01-17'); await page.selectOption('#da_motif', 'Événement familial important'); await page.check('#da_ok');
  s.panne = true; await page.click('#da_btn'); await page.waitForFunction(() => /Envoi impossible/.test((document.getElementById('notif-toast') || {}).textContent));
  s.panne = false; await page.click('#da_btn'); await page.waitForSelector('#modalBg', { state: 'hidden' }); verifier(s.carnet.demandesAbsence.length === 1, 'demande perdue ou en double');
});
essai('famille : message lu et approuvé', async ({ a, s }) => {
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE); await aller(page, 'parent-messages'); await page.click('text=Lu et approuvé'); await synchro(page);
  verifier(s.carnet.messages[0].accuses.some(x => x.jspId === 1), 'accusé de réception pas arrivé au serveur'); contient(await contenu(page), 'Lu et approuvé le');
});
essai('famille : règlement intérieur accepté', async ({ a, s }) => {
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE); await aller(page, 'reglement'); await page.check('#reglement-check'); await page.click('text=Valider mon acceptation'); await synchro(page);
  verifier(s.carnet.validationsReglement.some(v => v.jspId === 1 && v.version === 2), 'acceptation pas arrivée au serveur'); contient(await contenu(page), 'Règlement validé');
});
essai('famille : changer son mot de passe, puis se reconnecter', async ({ a }) => {
  const page = await a.ouvrir(site.url); await connecter(page, FAMILLE); await aller(page, 'parent-mdp');
  await page.fill('#mdp_actuel', F.MDP.famille); await page.fill('#mdp_nouveau', 'nouveau-essai-03'); await page.fill('#mdp_confirm', 'nouveau-essai-03');
  await page.click('button:has-text("Changer le mot de passe")'); await synchro(page);
  await page.evaluate(() => doLogout()); await saisirConnexion(page, FAMILLE); contient(await attendreErreur(page), 'incorrect'); await connecter(page, ['famille.essai', 'nouveau-essai-03']);
});

/* ───────── Sans réseau ───────── */
essai('sans réseau : rouvrir le carnet sur son téléphone, tout serveur coupé', async ({ a, s }) => {
  const propre = await F.servirFichiers();
  let coupe = false;
  try {
    let page = await a.ouvrir(propre.url); await connecter(page, FAMILLE);
    await page.waitForFunction(() => localStorage.getItem('carnet_acces_hors_ligne'));
    await page.waitForFunction(async () => (await navigator.serviceWorker.ready) && !!(await caches.match('/index.html'))); await page.close();
    s.panne = true; await propre.fermer(); coupe = true;
    page = await a.ouvrir(propre.url); await saisirConnexion(page, FAMILLE); await page.waitForSelector('#app', { state: 'visible' });
    contient(await contenu(page), 'Zoé Exemple', 'sans réseau'); contient(await page.textContent('#bandeauHorsLigne'), 'Pas de réseau', 'dans le bandeau');
  } finally { if (!coupe) await propre.fermer(); }
}, { copieCarnet: true });
essai('sans réseau : refusé avec un mauvais mot de passe ou un autre compte', async ({ a, s }) => {
  let page = await a.ouvrir(site.url); await connecter(page, FAMILLE); await page.waitForFunction(() => localStorage.getItem('carnet_acces_hors_ligne')); await page.close();
  s.panne = true; page = await a.ouvrir(site.url);
  await saisirConnexion(page, ['famille.essai', 'faux']); await page.waitForFunction(() => /ne correspond pas/.test(document.getElementById('loginError').textContent));
  await saisirConnexion(page, ['autre.essai', F.MDP.autre]); await page.waitForFunction(() => /dernier compte/.test(document.getElementById('loginError').textContent));
  verifier(!(await page.isVisible('#app')), 'carnet ouvert alors qu’il ne devrait pas');
});
essai('sans réseau : saisie du chef gardée, envoyée au retour, sans effacer celle d’un autre appareil', async ({ a, s }) => {
  const page = await a.ouvrir(site.url); await connecter(page, CHEF); await aller(page, 'retards');
  s.panne = true; await page.click('#content button:has-text("Ajouter")'); await page.selectOption('#f_jsp', '1'); await page.fill('#f_date', '2027-01-10'); await page.fill('#f_motif', 'Saisi sans réseau'); await page.click('.modal .btn-save');
  await page.waitForFunction(() => /gardées ici/.test(document.getElementById('sync-cloud-label').textContent)); verifier(!s.carnet.retards.some(r => r.motif === 'Saisi sans réseau'), 'la panne n’est pas simulée');
  s.ailleurs(c => c.retards.push({ id: 2, jspId: 2, date: '2027-01-10', duree: '5 min', motif: 'Saisi ailleurs', remarque: '' }));
  s.panne = false; await a.ctx.clock.runFor(31000); await synchro(page);
  const m = s.carnet.retards.map(r => r.motif).sort().join(', '); verifier(m === 'Motif retard Zoé, Saisi ailleurs, Saisi sans réseau', 'retards au serveur : ' + m);
});

/* ───────── Encadrement ───────── */
essai('encadrement : le chef ouvre toutes les pages du menu', async ({ a }) => {
  const page = await a.ouvrir(site.url); await connecter(page, CHEF);
  for (const sec of await page.$$eval('#sidebarAdmin .nav-item', els => els.map(e => /'([^']+)'/.exec(e.getAttribute('onclick'))[1]))) {
    await aller(page, sec).catch(e => { throw new Error('page ' + sec + ' : ' + e.message.split('\n')[0]); }); verifier((await page.innerHTML('#content')).length > 50, 'page vide : ' + sec);
  }
});
essai('encadrement : un animateur n’a que ses pages', async ({ a }) => {
  const page = await a.ouvrir(site.url); await connecter(page, ANIM);
  const t = await page.textContent('#sidebarSpecial'); contient(t, 'Absences', 'dans le menu'); verifier(!/Finance|Mots de passe/.test(t), 'menu trop large'); verifier(!(await page.isVisible('#sidebarAdmin')), 'menu du chef visible');
});
essai('encadrement : le chef accepte l’absence signalée, la famille la voit', async ({ a, s }) => {
  s.carnet.demandesAbsence.push({ id: 900, jspId: 1, prenom: 'Zoé', nom: 'Exemple', promotion: 'JSP 2', date: '2027-01-17', motif: 'Événement familial important', commentaire: '', ts: Date.parse('2027-01-12T10:00:00Z'), statut: 'en_attente', certificatRequis: false });
  let page = await a.ouvrir(site.url); await connecter(page, CHEF); await aller(page, 'absences'); await page.click('text=Enregistrer maintenant');
  await page.waitForFunction(() => /Absence enregistrée/.test((document.getElementById('notif-toast') || {}).textContent));
  verifier(s.carnet.absences.some(x => x.jspId === 1 && x.date === '2027-01-17' && x.excusee), 'absence pas créée'); await page.close();
  page = await a.ouvrir(site.url); await connecter(page, FAMILLE); contient(await aller(page, 'parent-absences'), 'Absence enregistrée', 'côté famille');
});

essai('encadrement : la Messagerie s’ouvre après « Prévenir la famille » (documents à fournir)', async ({ a }) => {
  const page = await a.ouvrir(site.url); await connecter(page, CHEF);
  await page.evaluate(() => prevenirFamilleDocuments(2)); await synchro(page); contient(await aller(page, 'messagerie'), 'Documents à fournir', 'dans la Messagerie');
});

/* ───────── Autres pages publiques ───────── */
essai('inscription : du début à l’envoi, réponses gardées si la page se recharge', async ({ a, s }) => {
  const page = await a.ouvrir(site.url + 'inscription.html'), suite = () => page.click('.page-etape:not(.cache) [data-suivant]'), cocher = (nom, v) => page.check(`input[name="${nom}"][value="${v}"]`);
  await page.waitForSelector('#formulaire', { state: 'visible' }); await suite(); verifier(await page.isVisible('#alerte'), 'formulaire vide accepté');
  await page.fill('#j_prenom', 'Nina'); await page.fill('#j_nom', 'Inventée'); await cocher('j_sexe', 'F'); await page.fill('#j_naissance', '2013-05-10'); await page.fill('#j_lieu', 'Ville-Essai'); await page.fill('#j_adresse', '1 rue de l’Essai');
  await page.selectOption('#j_ville', 'Cruzy'); await page.selectOption('#t_haut', 'S'); await page.selectOption('#t_bas', '36'); await page.selectOption('#t_pointure', '38');
  await page.reload(); await page.waitForSelector('#formulaire', { state: 'visible' }); verifier(await page.inputValue('#j_prenom') === 'Nina', 'réponses perdues au rechargement'); await suite();
  await page.fill('#r1_prenom', 'Parent'); await page.fill('#r1_nom', 'Inventé'); await cocher('r1_lien', 'Mère'); await page.fill('#r1_tel', '0000000000'); await page.fill('#r1_email', 'essai@example.org'); await suite();
  await cocher('a_retour', 'seul'); await suite(); for (const n of ['img_interne', 'img_web', 'img_presse']) await cocher(n, 'non'); await page.check('#rgpd');
  s.panne = true; await page.click('#btn_envoyer'); await page.waitForFunction(() => /Envoi impossible/.test(document.getElementById('alerte').textContent)); s.panne = false;
  await page.click('#btn_envoyer'); await page.waitForSelector('#fin', { state: 'visible' });
  const d = s.inscriptions; verifier(d.length === 1 && d[0].jsp.nom === 'Inventée' && d[0].representants[0].email === 'essai@example.org' && d[0].droitImage.web === false, 'candidature mal transmise : ' + JSON.stringify(d).slice(0, 300));
});
essai('inscription : fermée, un message le dit', async ({ a, s }) => {
  s.etatInscription = { ok: true, ouvertes: false }; const page = await a.ouvrir(site.url + 'inscription.html'); await page.waitForSelector('#fermees', { state: 'visible' }); verifier(!(await page.isVisible('#formulaire')), 'formulaire visible');
});
essai('révision : la page s’ouvre, neuve puis déjà visitée', async ({ a }) => {
  for (let i = 0; i < 2; i++) { const page = await a.ouvrir(site.url + 'revision.html'); verifier((await page.innerText('body')).length > 200, 'page vide'); await page.close(); }
});

(async () => {
  const filtre = (process.argv[2] || '').toLowerCase(), choisis = essais.filter(e => e.titre.toLowerCase().includes(filtre)), echecs = []; let connus = 0;
  if (!choisis.length) { console.error('Aucun essai ne correspond à « ' + filtre + ' »'); process.exit(1); }
  site = await F.servirFichiers(); navigateur = await F.ouvrirNavigateur();
  for (const e of choisis) {
    const s = new F.FauxServeur(), a = await F.appareil(navigateur, s, e.options); let pb = null;
    try { await e.f({ a, s }); } catch (x) { pb = x.message.split('\n').slice(0, 3).join(' '); }
    if (a.erreurs.length) pb = (pb ? pb + ' | ' : '') + 'erreur dans la page : ' + [...new Set(a.erreurs)].join(' ; ');
    if (a.vraieBase.length) pb = (pb ? pb + ' | ' : '') + 'appel à la vraie base (arrêté) : ' + a.vraieBase[0];
    await a.fermer();
    // Bug déjà signalé, pas encore corrigé : il ne bloque pas, mais le jour où il est corrigé il faut retirer la marque « bugConnu »
    const connu = e.options && e.options.bugConnu;
    if (connu && pb) { console.log('  CONNU  ' + e.titre + '\n           → ' + connu + '\n             (' + pb.slice(0, 160) + ')'); connus++; continue; }
    if (connu) pb = 'ce bug connu est corrigé : retirer « bugConnu » de cet essai';
    console.log((pb ? '  ÉCHEC  ' : '  ok     ') + e.titre + (pb ? '\n           → ' + pb : '')); if (pb) echecs.push(e.titre);
  }
  await navigateur.close(); await site.fermer();
  console.log(echecs.length ? `\n${echecs.length} échec(s) sur ${choisis.length} essais` : `\nTout est bon : ${choisis.length - connus} essais réussis${connus ? `, ${connus} bug déjà connu` : ''}`); process.exit(echecs.length ? 1 : 0);
})();

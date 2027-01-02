// Faux serveur du Carnet pour les tests : tout se passe sur cet ordinateur, avec des personnes INVENTÉES.
// Ne jamais mettre ici un vrai nom, un vrai compte ou un extrait du vrai carnet : le dépôt est public.
// Les règles imitées (qui voit quoi, qui peut écrire quoi) sont celles des fonctions SQL du dossier sql/ :
// si une de ces fonctions change, la partie qui lui correspond est à reprendre ici.
const http = require('http'), fs = require('fs'), path = require('path');
const { chromium } = require('playwright');

// CARNET_RACINE permet de tester une autre version du carnet (ex. une ancienne, sortie de l'historique)
const RACINE = path.resolve(process.env.CARNET_RACINE || path.join(__dirname, '..'));
const TYPES = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.json': 'application/json', '.webp': 'image/webp', '.pdf': 'application/pdf' };
const MAINTENANT = '2027-01-13T10:00:00+01:00'; // un mercredi, en pleine saison
const MDP = { chef: 'essai-chef-01', famille: 'essai-famille-01', autre: 'essai-autre-01', anim: 'essai-anim-01' };
const copie = x => JSON.parse(JSON.stringify(x));

// Carnet inventé : deux jeunes, leurs familles, le chef et un animateur
function carnetInvente() {
  return {
    saison: '2026-2027', allSaisons: ['2025-2026', '2026-2027'],
    users: [
      { id: 1, login: 'chef.essai', pass: MDP.chef, nom: 'Chef Essai', role: 'admin' },
      { id: 2, login: 'famille.essai', pass: MDP.famille, nom: 'Famille Exemple', role: 'parent', jspId: 1 },
      { id: 3, login: 'autre.essai', pass: MDP.autre, nom: 'Famille Modèle', role: 'parent', jspId: 2 },
      { id: 4, login: 'anim.essai', pass: MDP.anim, nom: 'Animateur Essai', role: 'special', acces: { absences: true, planning: true, organigramme: true } }
    ],
    jsps: [
      { id: 1, prenom: 'Zoé', nom: 'Exemple', promotion: 'JSP 2', ville: 'Ville-Essai', dateNaissance: '2012-05-10', sexe: 'F' },
      { id: 2, prenom: 'Léo', nom: 'Modèle', promotion: 'JSP 3', ville: 'Ville-Essai', dateNaissance: '2011-03-02', sexe: 'M' }
    ],
    absences: [
      { id: 1, jspId: 1, saison: '2026-2027', date: '2026-10-11', motif: 'Motif absence Zoé', excusee: true, excuse: true, remarque: '' },
      { id: 2, jspId: 2, saison: '2026-2027', date: '2026-10-11', motif: 'Motif absence Léo', excusee: false, excuse: false, remarque: '' }
    ],
    retards: [{ id: 1, jspId: 1, date: '2026-11-15', duree: '10 min', motif: 'Motif retard Zoé', remarque: '' }],
    comportements: [{ id: 1, jspId: 1, date: '2026-11-22', type: 'Félicitations', gravite: 'Légère', description: 'Description comportement Zoé' }],
    resultats: [
      { id: 1, jspId: 1, date: '2026-12-06', matiere: 'Matière Zoé', note: 16, sur: 20, appreciation: 'Appréciation Zoé' },
      { id: 2, jspId: 2, date: '2026-12-06', matiere: 'Matière Léo', note: 8, sur: 20, appreciation: 'Appréciation Léo' }
    ],
    planning: [
      { id: 1, date: '2026-12-06', titre: 'Séance passée', type: 'formation', lieu: 'Caserne Essai' },
      { id: 2, date: '2027-01-17', titre: 'Séance à venir', type: 'formation', lieu: 'Caserne Essai', heure: '09:00' },
      { id: 3, date: '2027-01-24', titre: 'Séance suivante', type: 'exercice', lieu: 'Caserne Essai' }
    ],
    messages: [
      { id: 101, jspId: 'tous', sujet: 'Message à tous', corps: 'Corps du message à tous', ts: Date.parse('2027-01-10T10:00:00Z'), lu: false, accuses: [] },
      { id: 102, jspId: '2', sujet: 'Message pour Léo', corps: 'Privé Léo', ts: Date.parse('2027-01-10T11:00:00Z'), lu: false, accuses: [] }
    ],
    reglement: { version: 2, texte: null, maj: '2026-09-01T08:00:00Z' }, validationsReglement: [],
    bilans: [], demandesAbsence: [], demandesAttestation: [], connexionsLog: [], habillement: [], mouvementsHabillement: [],
    stockHabillement: [], commandesHabillement: [], finance: [], icp: [], organigramme: null, subventions: null, competitions: [],
    questionsCulture: null, questionnaireReponses: [], questionnairesAssignes: [], equipesPedagogiques: []
  };
}

// Copie telle que l'appli la gardait à ses débuts : moins de rubriques, dates de tableur, « excuse » sans « e », pas de saison
function vieilleCopieLocale() {
  const d = carnetInvente();
  return {
    users: d.users.map(({ pass, ...u }) => u), jsps: d.jsps, retards: [{ ...d.retards[0], date: '2026-06-13T22:00:00.000Z' }], comportements: d.comportements,
    resultats: d.resultats, planning: d.planning, messages: d.messages, bilans: [],
    absences: [
      { id: 1, jspId: 1, date: '2026-06-13T22:00:00.000Z', motif: 'Appel', excuse: false, remarque: 'Statut : A — 1899-12-30T08:50:39.000Z' },
      { id: 2, jspId: 2, date: '2026-05-10', motif: 'Ancienne', excuse: true }
    ],
    // demande acceptée dont l'absence n'a jamais été créée : réparée au démarrage
    demandesAbsence: [{ id: 50, jspId: 1, date: '2026-10-04', motif: 'Maladie / blessure', certificatRequis: true, statut: 'validee', ts: 1 }]
  };
}

// Ce que le serveur montre à une famille (carnet_vue_famille)
function vueFamille(d, u) {
  const pareil = (x, y) => String(x) === String(y); // comme en SQL : « 2 » et 2 désignent le même jeune
  const communs = ['saison', 'allSaisons', 'planning', 'reglement', 'organigramme', 'questionsCulture', 'questionsCultureVersion', 'settingsCandidature', 'equipesPedagogiques'];
  const internes = ['connexionsLog', 'finance', 'icp', 'stockHabillement', 'commandesHabillement', 'mouvementsHabillement', 'competitions'];
  const moi = u.jspId, promo = (d.jsps.find(j => j.id === moi) || {}).promotion, r = {};
  Object.entries(d).forEach(([k, v]) => {
    if (communs.includes(k)) r[k] = v;
    else if (k === 'users') r.users = v.filter(x => x.login === u.login).map(({ pass, ...x }) => x);
    else if (k === 'jsps') r.jsps = v.filter(x => x.id === moi);
    else if (k === 'messages') r.messages = v.filter(m => ['tous', String(moi), 'niveau:' + promo].includes(String(m.jspId))).map(m => ({ ...m, accuses: (m.accuses || []).filter(a => a.jspId === moi) }));
    else if (Array.isArray(v) && !internes.includes(k)) r[k] = v.filter(x => pareil(x.jspId, moi));
  });
  return copie(r);
}
// Ce qu'une famille a le droit d'ajouter (carnet_fusion_famille) : tout le reste de son envoi est ignoré
function fusionFamille(d, recu, u) {
  const moi = u.jspId, r = copie(d);
  (recu.demandesAbsence || []).forEach(x => {
    if (x.jspId !== moi || r.demandesAbsence.some(y => y.id === x.id)) return;
    const { certificat, ...reste } = x;
    r.demandesAbsence.push({ ...reste, statut: 'en_attente', certificatRequis: x.motif === 'Maladie / blessure' });
  });
  (recu.validationsReglement || []).forEach(x => {
    if (x.jspId === moi && !r.validationsReglement.some(y => y.jspId === moi && y.version === x.version)) r.validationsReglement.push(x);
  });
  (recu.messages || []).forEach(m => (m.accuses || []).filter(a => a.jspId === moi).forEach(a => {
    const cible = r.messages.find(y => y.id === m.id);
    if (cible && !cible.accuses.some(z => z.jspId === moi)) { cible.accuses.push(a); cible.lu = true; }
  }));
  return r;
}

class FauxServeur {
  constructor(carnet) {
    this.carnet = carnet || carnetInvente(); this.version = 1;
    this.panne = false;      // true : plus de réseau
    this.bloque = false;     // true : trop d'essais
    this.aChanger = [];      // comptes qui doivent choisir un nouveau mot de passe
    this.inscriptions = []; this.etatInscription = { ok: true, ouvertes: true, code_requis: false }; this.appels = [];
  }
  ts() { return 'version-' + this.version; }
  // Écriture faite « ailleurs » (autre téléphone, appli d'appel)
  ailleurs(f) { f(this.carnet); this.version++; }
  rpc(nom, p) {
    this.appels.push(nom);
    if (this.panne) return { data: null, error: { message: 'TypeError: Failed to fetch' } };
    return { data: copie(this.repondre(nom, p || {})), error: null };
  }
  repondre(nom, p) {
    if (nom === 'inscription_etat') return this.etatInscription;
    if (nom === 'inscription_deposer') { this.inscriptions.push(copie(p.p_donnees)); return { ok: true }; }
    if (this.bloque) return { ok: false, erreur: 'bloque' };
    const u = this.carnet.users.find(x => x.login === p.p_login && x.pass === p.p_pass);
    if (!u) return { ok: false, erreur: 'identifiants' };
    if (nom === 'carnet_changer_mdp') {
      if (p.p_nouveau.length < 8) return { ok: false, erreur: 'court' };
      u.pass = p.p_nouveau; this.aChanger = this.aChanger.filter(l => l !== u.login); return { ok: true };
    }
    if (this.aChanger.includes(u.login)) return { ok: false, erreur: 'mdp_a_changer' };
    const famille = u.role === 'parent';
    switch (nom) {
      case 'carnet_lire': {
        const vue = famille ? vueFamille(this.carnet, u) : { ...this.carnet, users: this.carnet.users.map(({ pass, ...x }) => x) };
        const data = p.p_champs ? Object.fromEntries(p.p_champs.map(k => [k, vue[k]])) : vue;
        return { ok: true, data, updated_at: this.ts() };
      }
      case 'carnet_ecrire': {
        if (p.p_si_ts && p.p_si_ts !== this.ts()) return { ok: true, ecrit: false, updated_at: this.ts() };
        const passes = Object.fromEntries(this.carnet.users.map(x => [x.login, x.pass])), moi = (p.p_data.users || []).find(x => x.login === u.login);
        if (moi && moi.pass) passes[u.login] = moi.pass;
        const suite = famille ? fusionFamille(this.carnet, p.p_data, u) : copie(p.p_data);
        suite.users = (famille ? this.carnet.users : suite.users).map(x => ({ ...x, pass: passes[x.login] || x.pass }));
        this.carnet = suite; this.version++;
        return { ok: true, ecrit: true, updated_at: this.ts() };
      }
      case 'appel_lire': return { ok: true, data: { jsps: [], seances: [] } };
      case 'carnet_docs_famille_etat': return { ok: true, types: [], envois: [], profil: null };
      case 'carnet_sorties_famille': return { ok: true, reponses: {}, autres: {} };
      case 'carnet_sorties_admin': return { ok: true, reponses: [] };
      case 'carnet_docs_rh_liste': return { ok: true, docs: [] };
      case 'carnet_signalements_liste': return { ok: true, signalements: [] };
      case 'carnet_suivi_lire': return { ok: true, jours: [], cours: [], connexions: [] };
      case 'inscriptions_admin': return { ok: true, inscriptions: [], ouvertes: true };
      default: return { ok: true };
    }
  }
}

// Remplace la bibliothèque Supabase dans la page : chaque appel va au faux serveur
const FAUX_SUPABASE = `window.supabase = { createClient: () => ({
  rpc: (nom, params) => window.__fauxServeur(nom, JSON.parse(JSON.stringify(params || {}))),
  storage: { from: () => ({ upload: async () => ({ error: null }) }) } }) };`;

function servirFichiers() {
  const s = http.createServer((q, r) => {
    const f = path.join(RACINE, decodeURIComponent(q.url.split('?')[0]).replace(/\/$/, '/index.html'));
    if (!f.startsWith(RACINE + path.sep) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) { r.writeHead(404); return r.end(); }
    r.writeHead(200, { 'content-type': TYPES[path.extname(f)] || 'application/octet-stream', etag: '"' + fs.statSync(f).mtimeMs + '"' });
    fs.createReadStream(f).pipe(r);
  });
  return new Promise(ok => s.listen(0, '127.0.0.1', () => ok({ url: 'http://localhost:' + s.address().port + '/', fermer: () => { s.closeAllConnections(); return new Promise(f => s.close(f)); } })));
}

// Navigateur incapable de joindre autre chose que cet ordinateur : même en cas d'erreur dans un test,
// la vraie base ne peut pas être touchée.
const ouvrirNavigateur = () => chromium.launch({ args: ['--no-proxy-server', '--host-resolver-rules=MAP * ~NOTFOUND , EXCLUDE localhost'] });

// Un « appareil » : ses propres données locales, gardées tant qu'il n'est pas fermé
async function appareil(navigateur, serveur, { copieCarnet = false } = {}) {
  const ctx = await navigateur.newContext({ viewport: { width: 390, height: 844 }, locale: 'fr-FR', timezoneId: 'Europe/Paris', serviceWorkers: copieCarnet ? 'allow' : 'block' });
  ctx.setDefaultTimeout(8000);
  const a = { ctx, serveur, erreurs: [], dialogues: [], vraieBase: [] };
  await ctx.exposeFunction('__fauxServeur', (nom, p) => serveur.rpc(nom, p));
  await ctx.route(u => u.hostname !== 'localhost', r => {
    const u = r.request().url();
    if (/supabase-js/.test(u)) return r.fulfill({ contentType: 'text/javascript', body: FAUX_SUPABASE });
    if (/supabase\.co/.test(u)) a.vraieBase.push(u);
    return r.abort();
  });
  await ctx.clock.install({ time: new Date(MAINTENANT) });
  a.ouvrir = async url => {
    const page = await ctx.newPage();
    page.on('pageerror', e => a.erreurs.push(e.message));
    page.on('dialog', d => { a.dialogues.push(d.message()); d.accept(); });
    await page.goto(url, { waitUntil: 'load' });
    return page;
  };
  a.fermer = () => ctx.close();
  return a;
}

module.exports = { FauxServeur, carnetInvente, vieilleCopieLocale, servirFichiers, ouvrirNavigateur, appareil, MDP };

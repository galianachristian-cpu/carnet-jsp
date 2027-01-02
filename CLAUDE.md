# Carnet JSP : carnet de bord pour Claude

À lire en début de session. Ce dépôt est **public** et publié tel quel par GitHub Pages. Les jeunes sapeurs-pompiers sont des **mineurs** : **aucune donnée personnelle ici**, jamais (noms, dates de naissance, coordonnées, résultats, absences, comportement, documents RH, photos). Tout cela est dans Supabase et n'est lisible qu'après connexion. Ne jamais copier des données réelles dans un commit, un test ou un exemple.

## Le projet
- App web installable (PWA) en français pour la section JSP de Cruzy-Quarante (SDIS 34). Elle sert au chef de section et à l'encadrement (admin), aux familles (parents) et aux JSP.
- **`index.html`** : toute l'application (environ 25 600 lignes, un script principal).
- **`inscription.html`** : page publique d'inscription en ligne (QR code partagé sur WhatsApp).
- **`revision.html`** : révision de la doctrine et des référentiels SDIS 34, fiches et QCM, module Manœuvres.
- **`animation-seed.js`** : fiches de départ du guide d'animation, chargées à la demande.
- **`sql/`** : scripts SQL à exécuter à la main dans Supabase (SQL Editor). Le dépôt ne les applique pas.
- **`templates/`** : PDF de candidature à préremplir.
- `sw.js` : la copie gardée sur l'appareil s'affiche tout de suite, la version en ligne est téléchargée en arrière-plan et la page propose « Actualiser ». Les données Supabase ne passent jamais par le cache.
- Données : Supabase, surtout par des fonctions RPC : `carnet_lire` et `carnet_ecrire` (le carnet entier en JSON), `carnet_fusion_famille` (ce qu'une famille a le droit d'ajouter : demandes d'absence, etc.), `carnet_suivi_lire`/`carnet_suivi_noter`, `inscriptions_admin`, `appel_lire`, `carnet_changer_mdp`, `carnet_docs_rh_purger`. Table `attestations` et bucket de stockage des attestations.
- Services externes : EmailJS (e-mails), jsPDF, pdf-lib, SheetJS, QR code.
- Appli d'appel (dépôt jsp-cruzy) : elle envoie elle-même les absences au Carnet après chaque appel. Le Carnet rattrape ce qui manque tout seul à la connexion et au retour sur l'appli (`syncAppelAuto`), le bouton « Synchroniser » reste en secours.
- Rôles : admin (chef de section et encadrement), comptes spéciaux aux accès configurables, familles (vue parent), JSP.

## S'orienter dans le code
- **Carte complète : `docs/CARTE.md`**. Elle liste les sections (repères `// ═══` avec le titre en dessous) avec leur ligne de début, les sous-sections (`// ── titre ──`) et les noms des fonctions, pour `index.html`, `revision.html` et `inscription.html`. La consulter avant de relire un fichier, puis lire seulement la zone utile (Grep sur le nom, puis Read avec offset).
- Après une modification de ces fichiers, lancer **`node outils/carte.cjs`**. GitHub vérifie la carte à chaque envoi (`.github/workflows/carte.yml`) et signale si elle est périmée.
- Grands modules (titres de la carte) :
  - Suivi des JSP : absences, retards, comportement, résultats, ICP et barème, Hyrox, course 2 000 m du brevet, compétitions, questionnaires culture et lacunes, cursus JSP 1 à 4, passages de grade, félicitations, anniversaires, fiches RH et documents, trombinoscope.
  - Organisation de la section : planning, saisons, vacances scolaires (zone C), feuille d'appel, réunions du bureau, habillement (stock, commandes, mouvements), finance, subventions (mairie de Cruzy), tombola, organigramme, règlement intérieur.
  - Familles : accueil parent, planning, messagerie, attestations, demandes d'absence.
  - Formation : guide d'animation et quiz tablette, livret JSP officiel (Hérault) avec export PDF.

## Façon de travailler (d'après l'historique du dépôt)
1. **Une branche par fonctionnalité**, au nom parlant (ex. `passages-grade`, `course-podium`), puis une pull request fusionnée dans `main`.
2. Titres de commit en français, sous la forme « Module : ce qui change » (ex. « Passages de grade : … », « Tombola : … »).
3. Une modification de la base = un script daté dans `sql/` (`AAAA-MM-JJ_sujet.sql`). Avant de modifier une fonction existante, garder une copie de sa version précédente (comme `sql/sauvegarde_…`). C'est l'utilisateur qui exécute ces scripts dans Supabase.
4. `node outils/carte.cjs`, puis **`NODE_PATH=/opt/node22/lib/node_modules node tests/carnet.cjs`** (une vingtaine de secondes ; un mot en plus ne lance que les essais dont le titre le contient), puis vérifier la nouveauté dans un navigateur avant de fusionner : le site est mis en ligne dès que `main` change. GitHub relance les tests sur chaque PR : ne pas fusionner s'ils échouent.

## Tests automatiques (`tests/`)
- `carnet.cjs` : les essais (connexion sur appareil neuf et **déjà servi**, pages des familles, absences, sans réseau, encadrement, inscription). `faux-serveur.cjs` : faux Supabase et personnes inventées ; le navigateur de test ne peut joindre que cet ordinateur. **Jamais de vraie donnée dedans.**
- Nouvelle page famille, ou bug corrigé : ajouter un essai. Fonction SQL modifiée (`carnet_vue_famille`, `carnet_fusion_famille`…) : reprendre la même règle dans `faux-serveur.cjs`, qui ne vérifie pas le vrai SQL.
- `bugConnu` sur un essai : bug signalé à l'utilisateur, pas encore corrigé. La marque est à retirer avec la correction (le test échoue tant qu'elle reste).
- Tester une autre version : `CARNET_RACINE=<dossier> node tests/carnet.cjs`.

## Préférences de l'utilisateur
- Réponses en français, franches, sans jargon. Une seule étape à la fois quand il doit faire une manipulation lui-même (captures d'écran à l'appui).
- Ne jamais demander de mot de passe ni de clé dans la discussion : il les tape lui-même sur ses appareils. Aucune clé secrète dans ce dépôt public (seules les clés publiques déjà présentes, Supabase « anon » et EmailJS, sont admises).
- Quand il demande « des idées », proposer une liste numérotée : il répond par numéros.

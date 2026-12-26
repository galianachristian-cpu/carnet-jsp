# Sorties : réponses et covoiturage, plan de réalisation

**But :** les familles répondent présent/absent et proposent ou demandent des places ; le chef de section suit la liste.

**Architecture :** une table fermée `carnet_sorties_reponses` et trois fonctions ; l'événement du planning porte `reponse: { code, limite }`. Aucune fonction existante de la base n'est modifiée.

**Conception :** `docs/superpowers/specs/2026-12-26-sorties-reponses-covoiturage-design.md`

## Contraintes
- Entre familles présentes à la même sortie : prénom de l'enfant, places, téléphone s'il a été saisi. Rien d'autre.
- Aucune donnée réelle dans le dépôt ni les tests. Envois de messages toujours manuels.
- Réponse modifiable jusqu'à la date limite incluse (heure de Paris).
- `node outils/carte.cjs` après modification de `index.html`.

## Points à surveiller
- Événement supprimé ou case décochée : plus de réponse possible.
- Événement modifié : le `code` est conservé.
- Passage à « absent » : l'offre de places disparaît.
- Prénom ou téléphone contenant du HTML : affiché tel quel, jamais exécuté.
- Script SQL pas encore exécuté : message simple, aucune erreur ailleurs.

## Tâche 1 : base de données
**Fichier :** `sql/2026-12-26_sorties_reponses.sql`

**Produit :**
- `carnet_sortie_repondre(p_login, p_pass, p_code, p_presence boolean, p_transport text, p_places int, p_tel text)` → `{ok}` ou `{ok:false, erreur}` (`identifiants`, `bloque`, `mdp_a_changer`, `acces`, `introuvable`, `cloturee`, `format`). `p_transport` : `''`, `'offre'`, `'demande'` ; places 1 à 8 ; téléphone 20 caractères (chiffres, espaces, `+ . -`).
- `carnet_sorties_famille(p_login, p_pass)` → `{ok, reponses:{code:{presence,transport,places,tel}}, autres:{code:[{prenom,transport,places,tel}]}}`
- `carnet_sorties_admin(p_login, p_pass)` → `{ok, reponses:[{code,jspId,presence,transport,places,tel,maj}]}` (admin, ou spécial avec accès au planning)

- [ ] Test sur un PostgreSQL local avec faux `carnet_verifier` et données inventées : parent répond ; autre parent présent le voit ; parent absent ou sans réponse ne voit rien ; aucun nom de famille renvoyé ; date passée → `cloturee` ; code inconnu → `introuvable` ; absent efface le transport ; compte famille refusé sur `_admin`.
- [ ] Écrire le script (avec retour arrière en fin de fichier), relancer le test, valider.

## Tâche 2 : côté encadrement
**Fichier :** `index.html`
- `modalAddPlanning` / `savePlanning` : case `f_reponse`, date `f_limite` (par défaut la veille).
- `modalReponsesSortie(evtId)` : présents, absents, sans réponse, places offertes / demandées, relance WhatsApp préparée. Bouton dans le détail du jour.
- [ ] Test Playwright avec faux serveur, puis code, puis validation.

## Tâche 3 : côté famille
**Fichier :** `index.html`
- `blocReponseSortie(evt)` dans `modalJourParent` ; `modalRepondreSortie(evtId)` ; repère « Réponse attendue » dans `renderAgendaParent`.
- [ ] Test Playwright (téléphone) : répondre, changer, date passée, script absent, texte piégé ; puis code, carte, validation.

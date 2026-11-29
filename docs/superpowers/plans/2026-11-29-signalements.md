# Signalements : plan de réalisation

**Spec :** `docs/superpowers/specs/2026-11-29-signalements-design.md`
**Contraintes :** aucune donnée réelle dans le dépôt ; aucun e-mail ; module « comptes spéciaux » (clé `signalements`) ; script SQL exécuté à la main par le chef de section.

**Constat serveur :** `carnet_lire` donne tout le carnet aux comptes spéciaux, d'où la table à part. La publication est une écriture ordinaire dans `comportements` (champ `signalementId`) : la synchro existante s'applique, et « publié » = cette copie existe. Seul l'administrateur peut lire un signalement, donc le publier depuis l'appli.

## Tâche 1 : `sql/2026-11-29_signalements.sql`
Table `carnet_signalements` (RLS sans politique). Fonctions `carnet_signalements_ajouter(p_login,p_pass,p_items jsonb,p_motif,p_gravite,p_faits,p_par)`, `_liste`, `_modifier(p_login,p_pass,p_id,p_statut,p_suite)`, `_supprimer`, `_purger(p_login,p_pass,p_jsp)`.
Test (Postgres local) : droits par rôle, champs obligatoires, renvoi sans doublon, table illisible en direct.

## Tâche 2 : `index.html`
Section « SIGNALEMENTS » : saisie (brouillon gardé en mémoire pour survivre à la synchro), suivi administrateur, alerte 3/60 jours, publication et retrait, tableau de bord, fiche JSP, purge au départ d'un JSP.
Test (Playwright, fausse base) : nom obligatoire, aucun historique pour les animateurs, réseau coupé = saisie conservée, publication sans nom ni e-mail, retrait, HTML saisi neutralisé.

## Points de relecture
Script pas encore exécuté (message clair) ; double envoi ; déconnexion (rien ne reste en mémoire) ; JSP supprimé ; liste du bureau vide.

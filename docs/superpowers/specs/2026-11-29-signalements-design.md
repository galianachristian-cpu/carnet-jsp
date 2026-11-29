# Signalements des animateurs : conception courte (validée)

Dépôt concerné : `carnet-jsp` seulement.

## But
Permettre aux animateurs de signaler un fait sur un ou plusieurs JSP. Le chef de section reste seul à décider de ce que la famille voit.

## Saisie (compte partagé des animateurs, nouvel accès « Signalements » dans les comptes spéciaux)
- JSP (un ou plusieurs ; à plusieurs, un signalement par JSP).
- Motif : Comportement, Respect, Engagement, Tenue et ponctualité, Sécurité, Matériel, ou Point positif (entraide, progrès, initiative, esprit d'équipe).
- Gravité (sauf point positif) : à surveiller, important, urgent.
- Les faits (obligatoire), avec le rappel « Des faits, pas de jugement ».
- Signalé par (obligatoire) : liste des noms de l'organigramme.
- Rappel : un danger pour un jeune se dit tout de suite de vive voix.
- Après l'envoi : message de confirmation, aucun historique affiché.

## Suivi (compte administrateur seulement)
- Liste, pastille des nouveaux sur le tableau de bord, historique dans la fiche JSP.
- Statut : Nouveau, Vu, En cours, Clos. Champ « Suite donnée ».
- Alerte : 3 signalements du même motif pour un même JSP en 60 jours.

## Visibilité pour la famille
- Désactivée par défaut, signalement par signalement.
- Bouton « Visible par la famille », réservé au compte administrateur.
- À l'activation : texte relu et modifiable, copié dans « Comportement » (point positif = Félicitations), sans le nom du signalant.
- Désactivable : la copie est alors retirée.
- Aucun e-mail.

## Protection des données
- Table Supabase à part, sur le modèle des documents RH (accès direct fermé).
- Fonction « ajouter » : administrateur ou accès « Signalements ».
- Fonctions « lire », « modifier », « supprimer » : administrateur seulement, contrôlé par le serveur.
- L'activation est réservée à l'administrateur dans l'application. Elle ajoute une copie dans « Comportement » par la synchro habituelle. Le serveur ne bloque pas à part cette écriture : les comptes spéciaux peuvent déjà, techniquement, écrire dans le carnet.
- Suppression d'un JSP : ses signalements sont supprimés.
- Un script daté dans `sql/`, à exécuter à la main dans Supabase.
- Aucune migration : les comportements déjà saisis ne changent pas.

## Façons de faire envisagées
1. **Module séparé (choisi)** : notes internes distinctes de ce que voit la famille.
2. Case « visible par la famille » dans « Comportement » : un seul écran, mais filtrage familles à modifier, avec un risque d'exposer une note interne.

Pour ranger les signalements, deux choix : dans les données du carnet (pas de script, mais protection par l'écran seulement) ou dans une table à part (un script, contrôle par le serveur). La table à part est proposée, pour garantir que seul l'administrateur lit les signalements.

## Limites
- Le nom du signalant est déclaratif : le compte est partagé.
- « Administrateur seulement » vaut pour toute personne qui connaît ce mot de passe.
- Le module « Comportement » actuel reste utilisable par les comptes qui y ont accès : ils peuvent y saisir une remarque visible par la famille. Ne pas donner cet accès au compte des animateurs.

## Choix proposés (à corriger si besoin)
- Sans réseau : rien n'est gardé sur la tablette après fermeture ; la saisie reste à l'écran avec un message pour réessayer.
- « Point à faire en privé » : pas dans cette première version.

## Laissé au réalisateur
Mise en page, noms des fonctions et des colonnes, tests (avec des données fictives).

## État au 29/11/2026
Validé et développé (branche locale `signalements`). Tests : 22 sur le script (base locale), 21 en navigateur (fausse base), données fictives. **Pas encore en ligne** (accès en écriture au dépôt refusé dans la session) et **script Supabase pas encore exécuté**.

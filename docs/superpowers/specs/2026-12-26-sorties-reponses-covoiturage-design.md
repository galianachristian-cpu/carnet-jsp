# Sorties : présent / absent et covoiturage (conception)

## But
Le chef de section ne court plus après les réponses ni après les places avant une sortie.

## Ce que voit chacun
- **Chef de section** : sur un événement du planning, case « Demander une réponse aux familles » et date limite. Puis une liste : présents, absents, sans réponse, places proposées et demandées, et un message de relance WhatsApp préparé (jamais envoyé tout seul).
- **Famille** : sur l'événement, **Présent** ou **Absent**, modifiable jusqu'à la date limite incluse. Si présent : rien, « J'ai X places » ou « Il me faut une place », avec un téléphone facultatif saisi pour cette sortie seulement.
- **Entre familles** : seules les familles ayant répondu « présent » à cette sortie voient les offres et demandes des autres : prénom de l'enfant, places, et le téléphone s'il a été saisi. Rien d'autre.

## Hors périmètre
Équipages faits automatiquement, notifications, messagerie entre parents, autorisation de sortie signée.

## Contraintes
- Mineurs : aucun nom de famille ni autre donnée entre familles ; le serveur filtre, pas la page.
- Dépôt public : aucune donnée réelle dans le code, les tests ou les exemples.
- Aucune fonction existante de la base n'est modifiée.

## Façons de faire
1. Ranger les réponses dans le carnet (JSON). Simple à lire, mais il faudrait modifier deux fonctions sensibles (écriture et vue famille) et risquer qu'un appareil resté ouvert écrase des réponses.
2. **Retenue : une table à part, fermée**, avec ses propres fonctions qui vérifient identifiant et mot de passe (même principe que le RIB). Pas de conflit avec le carnet, filtrage fait à un seul endroit.

Choix validé avec l'utilisateur : les familles se voient entre elles, de la façon limitée décrite ci-dessus (l'autre choix, chef seulement, lui donnait le travail des équipages).

## Décisions de construction
- L'événement du planning porte `reponse: { code, limite }`. `code` est tiré au hasard : un numéro d'événement réutilisé après suppression ne reprend pas d'anciennes réponses.
- Une réponse par sortie et par JSP ; une nouvelle remplace la précédente.
- Côté encadrement : admin et comptes spéciaux ayant accès au planning.
- Sans réseau : les réponses demandent une connexion, message clair sinon.
- La table n'entre pas dans les copies du dimanche (réponses passagères).
- Le script SQL est exécuté par l'utilisateur, avec son accord. Tant qu'il ne l'est pas, la page l'annonce simplement et le reste du Carnet marche.

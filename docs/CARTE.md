# Carte du code

_Générée par `node outils/carte.cjs`, ne pas modifier à la main. Numéros de ligne : début de chaque section._

# index.html : 92 sections, 1258 fonctions

## Début du fichier (HTML et CSS) · ligne 1
- HEADER
- LOGIN
- LAYOUT
- JSP SELECTOR (admin)
- SECTION HEADER
- CARDS STATS
- TABLE
- BADGES
- MODAL
- PLANNING
- IMPORT SHEETS
- NOTE VISUELLE
- ACCUEIL PARENT
- IDENTITÉ VISUELLE (logo 2026)
- Accueil parent : carte « Prochaine séance »
- Planning parent : bascule Agenda / Calendrier + vue Agenda
- GUIDE D'ANIMATION
- QUIZ TABLETTE
- HYROX
- FINITIONS VISUELLES (2026)
- Candidats au brevet
- Bannière d'accueil
- Couleurs des promotions
- Bibliothèque de cours (famille / JSP)
- Assiduité numérique (chef de section)
- Bandeau du haut sur téléphone
- Bouton de connexion : chargement
- Fiche JSP
- Menu du bas + tiroir (téléphone)
- Bandeau « nouvelle version »
- Recherche rapide
- Pastilles d'état
- Anniversaires
- Brief du jour (plein écran)
- Carte d'anniversaire du JSP
- Assiduité de la saison
- Sauvegardes
- Documents de la saison
- Bouton agenda
- Accueil parent : ce mois-ci
- Modèles de messages
- Fiche : actions
- Tableaux en cartes sur téléphone
- Écrans vides
- Notifications
- Mots de passe

## DONNÉES & CONFIG · ligne 1662

## SYNC CLOUD — Supabase · ligne 1666
- Protection contre l'écrasement par un appareil resté ouvert

Fonctions : `mdpAChangerEnCours`, `cloudLire`, `cloudEcrire`, `sansMotsDePasse`, `cacheLocal`, `canonJSON`, `snapshotBase`, `estObjetSimple`, `fusion3`, `listeAvecIds`, `fusionListes`, `index`, `sansId`, `appliquerDansDB`, `rafraichirEcranSiLibre`, `setSyncStatus`

## HORS LIGNE — séances sans réseau · ligne 1846

Fonctions : `hlBase`, `hlIDB`, `hlMarque`, `hlMemoriserAttente`, `hlEnvoye`, `hlLireAttente`, `hlReprendre`, `hlEmpreinte`, `hlNoterAcces`, `hlVerifierAcces`, `hlConnexionSansReseau`, `a`, `hlMotDePasseRefuse`, `hlBandeau`, `hlRelancer`, `saveData`, `loadFromCloud`, `lireCopieLocale`, `loadData`, `verifierFraicheurCloud`, `initCloudSync`

## DEMANDES D'ABSENCE DES FAMILLES · ligne 2203
- Motifs d'absence proposés aux familles
- Côté parent
- Côté chef / comptes avec accès Absences

Fonctions : `showToast`, `escTexte`, `dateISOLocale`, `p`, `normaliserDateAbsence`, `dateAbsenceNormalisee`, `cleSuppressionSync`, `memoriserSuppressions`, `estSupprimeSync`, `motifAbsence`, `certificatManquant`, `remarqueDemande`, `reparerAbsencesDemandes`, `sansBalise`, `assainirObjet`, `assainirIdentites`, `normaliserAbsences`, `fusionnerDemandes`, `majCloudAtomique`, `fusionnerDemandesDepuisCloud`, `majBadgeDemandesAbsence`, `rafraichirDemandesAbsence`, `modalDemandeAbsence`, `majFormDemandeAbsence`, `envoyerCertificatAbsence`, `certificatErreurTexte`, `envoyerDemandeAbsence`, `modalCertificatAbsence`, `validerCertificatAbsence`, `renderDemandesParent`, `certif`, `certificatChefHtml`, `blocDemandesAbsence`, `traiterDemandeAbsence`

## CONFIG EMAILJS · ligne 2641

Fonctions : `initEmailJS`

## SYNC DEPUIS L'APPLI D'APPEL · ligne 2660

Fonctions : `_normNomAppel`, `_majBoutonsSync`, `modalAssocierJSPAppel`, `enregistrerAssociationsAppel`, `syncAbsencesFromAppel`, `syncAppelAuto`

## AUTH · ligne 2817
- Nouveau mot de passe obligatoire

Fonctions : `inputPasswordAvecOeil`, `togglePasswordField`, `demanderNouveauMdp`, `err`, `doLogin`, `doLogout`

## COMPTES SPÉCIAUX — accès configurables · ligne 3020

Fonctions : `migrerComptesSpeciaux`, `buildSidebarSpecial`

## GUIDE D'ANIMATION — fiches par cours, déroulé par séance, quiz tablette · ligne 3100
- Affichage d'une fiche
- Retour après séance
- Édition d'une fiche
- Édition du déroulé d'une séance

Fonctions : `getAnim`, `animCle`, `animPeutModifier`, `animInjecterFichesDepart`, `animDateParDefaut`, `animItemsDuJour`, `animBadgeStatut`, `animJs`, `renderAnimation`, `renderAnimSeance`, `renderAnimFiches`, `animBoutonsSupport`, `animBibliotheque2026`, `animFicheHTML`, `animOuvrirFiche`, `animValiderFiche`, `animImprimerFiche`, `animRetour`, `animEnregistrerRetour`, `animLignes`, `animEditerFiche`, `animAfficherEdition`, `animSynchroEdition`, `v`, `animEnregistrerFiche`, `animMinutes`, `animDerouleAuto`, `animEditerSeance`, `animRemplirDerouleAuto`, `animEnregistrerSeance`

## BRIEF DU JOUR — écrans plein écran pour le café des animateurs · ligne 3498

Fonctions : `bjInfos`, `bjDecouper`, `bjListe`, `bjEcrans`, `ajouter`, `niveauBrief`, `bjOuvrir`, `bjAfficher`, `bjAjuster`, `bjAller`, `bjTouche`, `bjPleinEcran`, `bjGarderAllume`, `bjFermer`, `bjImprimer`, `bjPreparer`, `bjEnregistrer`, `v`

## QUIZ TABLETTE (plein écran, façon Kahoot) · ligne 3677

Fonctions : `animLancerQuizFiche`, `animLancerQuizSeance`, `aqEl`, `aqOuvrir`, `aqFermer`, `aqBarre`, `aqAccueil`, `aqNbEquipes`, `aqRendreNoms`, `aqDemarrer`, `aqBip`, `aqQuestion`, `aqDessinerTimer`, `aqChoix`, `aqCocher`, `aqReveler`, `aqSuite`, `aqClassement`, `aqFin`, `marche`

## HYROX CASERNE — saisie des résultats par séance + progression par JSP · ligne 3831

Fonctions : `hyRep`, `hyNivDe`, `hyPastille`, `hyIdNorm`, `hyEstInvite`, `hyInvites`, `hyNomJsp`, `hyData`, `hyLigne`, `hySauverPlusTard`, `hyPromo`, `hyEnSecondes`, `hyFormat`, `renderAnimHyrox`, `ligne`, `hyRafraichir`, `hyCycleNiv`, `hyChoisirBinome`, `hyPartenaire`, `hyAjouterInvite`, `hySupprimerInvite`, `hyMaj`, `hyDepart`, `hyArrivee`, `hyProgression`

## SUIVI HYROX (section du menu) — progression, grades et étoiles par JSP · ligne 4083

Fonctions : `hyHistorique`, `hyNiveauMoyen`, `hyGrade`, `niv`, `hyGalons`, `renderHyroxSection`, `hyFicheJsp`, `hyEtoile`, `hyCoche`

## COURSE (endurance 2 000 m du brevet) · ligne 4206
- Saisie
- Suivi
- Tableau (comme la feuille « temps »)
- Podium
- Fiche d'un JSP
- Page famille : la course de mon enfant (données filtrées par le serveur : carnet_vue_famille)
- Coller un relevé (feuille papier, tableur, message…)

Fonctions : `getCourse`, `crSauverPlusTard`, `crEnSecondes`, `crFormat`, `crAllure`, `crDates`, `crJspsTries`, `crHistorique`, `crRafraichir`, `crEcartObjectif`, `renderCourse`, `t`, `renderCourseSaisie`, `crNouvelleSeance`, `crMajDistance`, `crMajTemps`, `crSupprimerSeance`, `crDepart`, `crDemarrerChrono`, `crArreterChrono`, `crArrivee`, `crLancerTicker`, `renderCourseSuivi`, `crMajObjectif`, `renderCourseTableau`, `crAvatar`, `crPodiumHTML`, `renderCoursePodium`, `garde`, `chip`, `crFicheJsp`, `crGraphique`, `renderParentCourse`, `crNorm`, `crTrouverJsp`, `crImporter`, `crImportAnalyser`, `crImportApercu`, `opts`, `crImportEnregistrer`, `showSection`

## HELPERS · ligne 4655

Fonctions : `fmtDate`, `jspNom`, `jspOptions`, `noteColor`, `noteDots`, `libelleTypePlanning`, `fmtHeurePlanning`, `heurePlanning`, `triPlanning`, `planningTypeBadge`, `joursAvant`, `texteRebours`, `evtFeuillet`, `promoClasse`, `promoBadge`, `banniereAccueil`

## FICHE JSP EN UN CLIC (admin) · ligne 4734

Fonctions : `ficheJSP`, `sur20`, `tel`

## MENU DU BAS (téléphone) · ligne 4792

Fonctions : `majNavBas`, `ouvrirMenuMobile`, `fermerMenuMobile`

## ÉTAT D'UN JSP (pastille du trombinoscope) · ligne 4817

Fonctions : `etatJSP`, `pastilleEtat`

## ANNIVERSAIRES (tableau de bord) · ligne 4844

Fonctions : `carteAnniversaires`, `quand`, `anniversairesFamillesActifs`, `basculerAnniversairesFamilles`, `carteAnniversairesFamille`, `quand`, `av`

## CARTE D'ANNIVERSAIRE DU JSP (le jour J, sur son propre Carnet) · ligne 4896

## Jour d'anniversaire cette année (29 février → 28 février les années non bissextiles) · ligne 4899

Fonctions : `annivCetteAnnee`, `estAnniversaireAujourdhui`, `annivDessiner`, `ls`, `rr`, `rnd`, `annivOuvrirCarte`, `annivFermerCarte`, `annivTelecharger`, `annivPartager`, `banniereAnniversaireJSP`

## CANDIDATS AU BREVET · ligne 5023

Fonctions : `brevetAnnee`, `brevetAge`, `brevetPassagePrevu`, `brevetPresente`, `brevetCandidat`, `brevetPresenter`, `brevetEtapes`, `brevetAnneau`, `brevetPastille`, `brevetMarquer`, `carteBrevet`, `blocBrevetJSP`, `brevetAccueilSpecial`

## PASSAGES DE GRADE (soirée coquillage) · ligne 5108
- Carte « Félicitations, tu passes JSP n »

Fonctions : `gradeNum`, `getPassagesGrade`, `gradeAnnee`, `gradeSession`, `coquillagePlanning`, `net`, `gradeDateDepuisPlanning`, `renderPassagesGrade`, `dejaPasse`, `ligne`, `gradeBesoins`, `gradePorteJSP`, `gradeRecuperables`, `gradeCarteStock`, `gradeCommander`, `gradeDecider`, `gradeTousPassent`, `gradeAbsentsSoir`, `gradeAppliquer`, `gradeAnnuler`, `gradeDessiner`, `ls`, `rr`, `pastille`, `gradeOuvrirCarte`, `banniereGradeJSP`, `gradeImprimerRemise`, `coul`, `pastille`, `gradeImprimerCartes`

## CARTES DE FÉLICITATIONS (brevet, podium, cross…) · ligne 5505

Fonctions : `carteAuto`, `modalFeliciter`, `felicMotif`, `felicLire`, `felicApercu`, `felicEnregistrer`, `felicSupprimer`, `felicDessiner`, `ls`, `rr`, `ajuste`, `rnd`, `felicAfficher`, `felicOuvrir`, `banniereFelicJSP`

## SUIVI DU CURSUS (check-list par JSP : rien oublier de JSP 1 à JSP 4) · ligne 5640

Fonctions : `getCursus`, `cursusItemsJSP`, `etapesJSP`, `etapeCourt`, `etapeChip`, `etapeBasculer`, `etapesRafraichir`, `dateCoquillage`, `carteEtapes`, `blocEtapesFiche`, `cursusCompetences`, `cursusAPS`, `cursusEtat`, `renderCursus`, `nb`, `pastille`, `cellEtapes`, `cellItem`, `ligne`, `cursusMaj`, `cursusModalItems`, `cursusDessinerItems`, `cursusBrouillonType`, `cursusBrouillonGrade`, `cursusEnregistrerItems`

## PROGRESSION PAR JSP (préparer les passages de grade) · ligne 5859

## Cours du programme de l'année pour le niveau du JSP : vu (présent), manqué (absent), à venir · ligne 5865

Fonctions : `progCours`, `absentLe`, `progQCM`, `s20`, `progCourse`, `t`, `progICP`, `progCouleur`, `progBilan`, `nv`, `progJauge`, `renderProgression`, `carte`, `renderProgressionJSP`, `ligneCours`, `bloc`, `lien`, `progOuvrir`, `peutProgression`

## FICHES RH ET DOCUMENTS (une fiche par JSP) · ligne 5983
- Validité des pièces : certificat médical et aptitude valables un an (date modifiable pièce par pièce)
- Tailles : mêmes données que l'Habillement (DB.habillement), pas de double saisie
- Vue « Pièces manquantes » : tableau JSP × pièces, une pastille de couleur par case
- Relance d'une famille (WhatsApp ou e-mail préparé : c'est toujours le chef de section qui envoie)
- Tableau des pièces manquantes à imprimer (paysage)
- Ajout d'un document (photo ou PDF)

Fonctions : `peutFicheRH`, `rhTypeLabel`, `rhErreurTexte`, `rhRpc`, `rhCharger`, `ouvrirFicheRH`, `renderFicheRH`, `rhDocsJSP`, `rhAttendues`, `verifie`, `rhAjoutMois`, `rhValiditeEnr`, `rhValiditeCalculee`, `rhValidite`, `rhJoursRestants`, `rhEtatValidite`, `rhNoterValidite`, `rhModalValidite`, `rhEnregistrerValidite`, `rhValiditesAPartager`, `rhPartagerValidites`, `rhHtml`, `champ`, `rhTaillesArticles`, `rhTaillesListe`, `rhTaillesHtml`, `rhModalTailles`, `rhEnregistrerTailles`, `val`, `habMajTailles`, `rhEtatPiece`, `rhTableauHtml`, `pastille`, `resume`, `rhDe`, `rhDerniereRelance`, `rhTexteRelance`, `rhRelancer`, `rhRelanceOuvrir`, `rhRelanceNoter`, `rhImprimerTableau`, `cel`, `rhChoisirFichier`, `rhLireBase64`, `rhAlleger`, `rhEnvoyer`, `rhOuvrir`, `rhChangerType`, `rhSupprimer`, `rhImprimer`, `lig`, `candidaturePrecocher`

## FAMILLES : PIÈCES DU DOSSIER ET PROFIL DE L'ENFANT · ligne 6446
- Côté famille : carte « Dossier » sur l'accueil

Fonctions : `famEnvoi`, `famNbAVerifier`, `ok`, `famTraite`, `famValiderPiece`, `famRefuserPiece`, `famLibelleTaille`, `famDifferences`, `famProfilsHtml`, `famAppliquerProfil`, `famRefuserProfil`, `famErreurTexte`, `famCharger`, `carteDossierFamille`, `famDossierHtml`, `famEnvoyer`, `famModalProfil`, `typeInput`, `champ`, `titre`, `grille`, `famEnvoyerProfil`

## RECHERCHE RAPIDE (admin) : JSP et rubriques · ligne 6636

Fonctions : `sansAccents`, `ouvrirRecherche`, `fermerRecherche`, `afficherResultatsRecherche`, `ok`

## ASSIDUITÉ DE LA SAISON (tableau de bord) · ligne 6687

Fonctions : `statsAssiduite`, `concerne`, `carteAssiduite`, `pc`, `assidTip`

## SAUVEGARDES (copies datées sur l'appareil + fichier) · ligne 6740
- Copies du dimanche dans le cloud (Supabase, partie fermée de la base)

Fonctions : `sauvDB`, `sauvOp`, `copieSansMotsDePasse`, `sauvegardeAuto`, `fmtTaille`, `fmtQuand`, `afficherSauvegardes`, `telechargerSauvegarde`, `restaurerCopie`, `restaurerDepuisFichier`, `confirmerRestauration`, `appliquerRestauration`, `restaurerDonnees`, `sauvCloudRpc`, `sauvCloudErreur`, `afficherSauvegardesCloud`, `copieCloudMaintenant`, `telechargerCopieCloud`, `restaurerCopieCloud`

## DOCUMENTS DE LA SAISON (suivi des pièces par JSP) · ligne 6895

Fonctions : `docsSaison`, `docsManquants`, `carteDocuments`, `modalDocuments`, `cocherDocument`, `prevenirFamilleDocuments`, `blocDocumentsFiche`

## EXPORT AGENDA (.ics) — Google Agenda, iPhone, Outlook · ligne 6963

Fonctions : `exporterAgenda`, `esc`, `jourSuivant`, `hash`, `plier`

## PRÉSENCE D'UN JSP (séances de formation passées de la saison) · ligne 6996

Fonctions : `presenceJSP`, `absentLe`

## ACCUEIL PARENT : « Ce mois-ci » et « À faire » · ligne 7009

Fonctions : `carteMoisParent`, `tuile`

## MODÈLES DE MESSAGES (carnet de liaison) · ligne 7048

Fonctions : `prochainEvenement`, `jourLong`, `appliquerModeleMessage`

## DOCUMENTS IMPRIMABLES (rétrospective, attestations) · ligne 7079

Fonctions : `ouvrirDocumentImprimable`

## TOMBOLA : affiche A4 (lot offert par l'Amicale) · ligne 7114

Fonctions : `getTombola`, `tbChargerPolices`, `tbDateLongue`, `tbPrix`, `tbJambonUrl`, `tbRayons`, `tombolaAfficheHtml`, `renderTombola`, `champ`, `tbAjusterApercu`, `tbMaj`, `tbReinitialiser`, `tbPhoto`, `tbPhotoRetirer`, `tbNomFichier`, `tbChargerScript`, `tombolaPdf`, `tombolaImprimer`

## RÉUNIONS DU BUREAU : ordre du jour (trame) + compte rendu · ligne 7376
- Actions à suivre (décisions → qui fait quoi, pour quand)
- Écran principal
- Trame de l'ordre du jour (reprise à chaque nouvelle réunion)
- Impression : ordre du jour ou compte rendu (Imprimer / Enregistrer en PDF)

Fonctions : `getTrameReunion`, `getReunions`, `reuListe`, `reuMembresBureau`, `ajouter`, `reuPersonnes`, `reuSecretaireParDefaut`, `reuDateLongue`, `reuHeure`, `reuTexteMultiligne`, `reuCompte`, `reuCrRedige`, `reuActions`, `reuActionsOuvertes`, `reuCarteActionsEnCours`, `reuActionFaite`, `reuBlocActions`, `ligne`, `reuMajAction`, `reuAjouterAction`, `reuSupprimerAction`, `renderReunions`, `ligne`, `reuNouvelle`, `reuOuvrir`, `reuFermer`, `reuCourante`, `reuToucher`, `reuMaj`, `reuMajPoint`, `reuStatut`, `reuTousPresents`, `reuAjouterPersonne`, `reuRetirerPersonne`, `reuMajCompteur`, `reuAjouterPoint`, `reuSupprimerPoint`, `reuDeplacerPoint`, `reuSupprimer`, `renderReunionDetail`, `optionsStatut`, `ligneP`, `zone`, `point`, `champ`, `reuModalTrame`, `reuDessinerTrame`, `reuTrameAjouter`, `reuTrameRetirer`, `reuTrameDefaut`, `reuTrameEnregistrer`, `reuImprimer`, `noms`

## RÉTROSPECTIVE DE LA SAISON (par JSP) · ligne 7736

Fonctions : `retrospectiveJSP`, `dansSaison`, `sur20`, `absentLe`

## ATTESTATIONS (admin) · ligne 7775
- PDF de l'attestation (jsPDF) : même texte que la version imprimée
- Demandes d'attestation faites par les familles
- Attestations en lot (une page par jeune), depuis le planning

Fonctions : `modalAttestation`, `attestationType`, `attestationPreRemplir`, `set`, `attestationCorps`, `coche`, `attestationLireForm`, `attestationNoter`, `attestationHistoriqueHtml`, `genererAttestation`, `attestationPdf`, `nettoie`, `poser`, `attestationNomPdf`, `telechargerAttestationPdf`, `attestationHeberger`, `envoyerAttestationFamille`, `modalDemandeAttestation`, `envoyerDemandeAttestation`, `v`, `renderDemandesAttestationParent`, `blocDemandesAttestation`, `attestationDepuisDemande`, `set`, `marquerDemandeAttestation`, `modalAttestationLot`, `attestationLotPreRemplir`, `set`, `genererAttestationLot`, `v`, `lienTel`, `motDePasseAleatoire`, `nextId`

## DASHBOARD ADMIN · ligne 8142

Fonctions : `renderDashboard`

## SECTION JSP (admin) · ligne 8213

## TROMBINOSCOPE · ligne 8216

Fonctions : `renderTrombinoscope`, `card`, `printTrombinoscope`, `card`, `renderJSPs`, `renderLignesJSPs`, `filtrerJSPs`, `norm`, `champsComplementairesHTML`, `lireChampsComplementaires`, `modalAddJSP`, `saveJSP`, `modalEditJSP`, `previewPhoto`, `updateJSP`, `deleteJSP`

## CANDIDATURE JSP — génération PDF pré-remplis · ligne 8623

Fonctions : `escAttr`, `splitDateISO`, `gradeNumero`, `modalCandidatureJSP`, `genererDossierCandidature`, `setStatus`, `val`, `chk`, `remplirBrevet`, `T`, `X`, `remplirRH`, `T`, `X`

## ABSENCES (admin) · ligne 8980

Fonctions : `getAbsenceStats`, `renderAbsences`, `blocHistoriqueDemandes`

## ASSIDUITÉ : compteur des familles, alerte à 2 absences, mail de rappel, excuses tardives · ligne 9094
- 1. Compteur visible par les familles
- 2. Alerte pour l'encadrement : JSP à 2 absences non justifiées ou plus
- 3. Mail de rappel : préparé, relu, envoyé à la main
- 4. Candidats au brevet : point d'attention sur la présence
- 5. Excuse posée après le début de la séance

Fonctions : `peutVoirAbsences`, `absencesNonJustifiees`, `compteurAbsencesFamille`, `jspsARappeler`, `dernierRappel`, `carteRappelAbsences`, `modalRappelAbsences`, `jour`, `envoyerRappelAbsences`, `presenceBrevetHtml`, `debutSeance`, `excuseTardive`, `badgeTardive`, `absToutSelectionner`, `absMajSelection`, `absSupprimerSelection`, `filterAbsence`, `modalAddAbsence`, `saveAbsence`

## RETARDS (admin) · ligne 9285

Fonctions : `renderRetards`, `modalAddRetard`, `saveRetard`

## SIGNALEMENTS : saisie par les animateurs, suivi réservé à l'admin · ligne 9332
- Saisie
- Suivi (admin)
- Tableau de bord et fiche JSP (admin)

Fonctions : `sigAdmin`, `sigPeutSignaler`, `sigOublier`, `sigErreurTexte`, `sigUuid`, `sigVide`, `sigPublie`, `sigDate`, `sigCharger`, `demande`, `sigRafraichir`, `sigMajBadge`, `sigAlertes`, `sigFormHtml`, `puce`, `titre`, `sigRedessinerForm`, `sigBasculerJsp`, `sigChoisir`, `sigEnvoyer`, `sigAlertesHtml`, `sigLigneHtml`, `sigSuiviHtml`, `renderSignalements`, `sigEnregistrer`, `sigModalPublier`, `sigPublier`, `sigDepublier`, `sigRetirer`, `sigSupprimer`, `sigCarteHtml`, `sigCarte`, `sigFicheHtml`, `blocSignalementsFiche`

## COMPORTEMENT (admin) · ligne 9547

Fonctions : `renderComportement`, `modalAddComportement`, `saveComportement`

## RÉSULTATS (admin) · ligne 9606

Fonctions : `renderResultats`, `modalAddResultat`, `saveResultat`

## QUESTIONNAIRES CULTURE — QCM mensuels par niveau · ligne 9673

Fonctions : `getLabelMoisRang`, `migrerQuestionsCultureSiNecessaire`, `qcSignature`, `migrerQuestionsCultureV2`, `getQuestionsCulture`, `getRangsDisponibles`, `modalGererQuestionsMois`, `modalEditQuestionCulture`, `optionsCoursQuestion`, `libelle`, `saveQuestionCulture`, `supprimerQuestionCulture`, `reinitialiserQuestionsMois`

## LACUNES : questions ratées → cours à réviser · ligne 16568

Fonctions : `qcHashTexte`, `qcRefCours`, `qcInfoCours`, `qcQuestionsParId`, `qcReponsesJSP`, `qcLacunesJSP`, `qcNbQuestionsRepondues`, `qcBlocRevision`

## BIBLIOTHÈQUE DE COURS (famille / JSP) : les supports PDF du cycle, « À relire » en tête · ligne 16760
- Assignation de questionnaire à un JSP
- Envoi / assignation à tout un niveau (JSP 1, 2, 3 ou 4)
- Envoi du questionnaire par mail
- Contrôle annuel

Fonctions : `bibTheme`, `bibIcone`, `bibNorm`, `bibStatsParLien`, `bibCarte`, `bibGrille`, `renderParentCours`, `bibMode`, `bibFiltrer`, `bibHasard`, `renderLacunesQuestionnaires`, `lienCours`, `renderQuestionnaires`, `renderBilanQuestionnaires`, `choisirJspPourQuestionnaire`, `majModesQuestionnaire`, `lancerQuestionnaire`, `modalQuestionnaireLive`, `repondreQuestionnaireLive`, `modalQuestionnaireSaisie`, `validerQuestionnaireSaisie`, `finaliserQuestionnaire`, `notifierQuestionnaire`, `assignerQuestionnaire`, `notifierAssignation`, `envoiEmailSilencieux`, `messageQuestionnaireMail`, `messageAssignation`, `envoyerAuxFamilles`, `envoyerQuestionnaireGroupe`, `assignerQuestionnaireGroupe`, `envoyerQuestionnaireParMail`, `piocherQuestionsAnnuelles`, `choisirJspPourControleAnnuel`, `lancerControleAnnuel`, `modalControleAnnuelLive`, `repondreControleAnnuelLive`, `modalControleAnnuelSaisie`, `validerControleAnnuelSaisie`, `finaliserControleAnnuel`, `notifierControleAnnuel`

## COMPÉTITIONS JSP · ligne 17608

Fonctions : `renderCompetitions`, `modalNouvelleCompetition`, `saveNouvelleCompetition`, `showCompetition`, `sauvegarderNoteCompetition`, `modalEditerClassement`, `saveClassement`, `supprimerCompetition`, `exporterCompetitionPDF`

## PLANNING (admin) · ligne 17888

## GESTION DES SAISONS · ligne 17891

## VACANCES SCOLAIRES — Zone C (Montpellier) · ligne 17894
- Partage du planning du mois (WhatsApp)

Fonctions : `estJourVacances`, `getNomVacances`, `getCouvertureVacances`, `getSaisonMois`, `getSaisonFromDate`, `changerSaisonHisto`, `changerSaison`, `modalNouvelleSaison`, `renderPlanning`, `countMois`, `getSectionLabelPlanning`, `resoudreMoisActifPlanning`, `getProgrammeJourPartage`, `donneesPlanningMois`, `nomVacancesLong`, `dateCourtePartage`, `cycleLabel`, `genererTextePlanningMois`, `legendePartagePlanning`, `estJourVacancesMois`, `ouvrirWhatsAppPlanning`, `copierTextePlanning`, `decouperTexteCanvas`, `dessinerImagePlanning`, `ls`, `rr`, `nomFichierPlanning`, `telechargerImagePlanning`, `partagerImagePlanning`, `changerMoisPartage`, `rafraichirPartagePlanning`, `modalPartagerPlanning`, `modalAddPlanning`, `v`, `savePlanning`, `erreur`, `importSheets`

## VUES PARENTS · ligne 18517

Fonctions : `getMyJSP`

## ACCUEIL PARENT — carte « Prochaine séance » · ligne 18522

Fonctions : `getCycleJSP`, `texteCompteARebours`, `renderCarteProchaineSeance`, `boutonAbsence`, `renderParentAccueil`, `genGraphResultats`, `genDonut`, `hyAvecQui`, `renderCarteHyroxParent`, `carte`, `renderParentAbsences`, `renderParentRetards`, `renderParentComportement`, `renderParentResultats`, `renderParentQuestionnaires`, `lancerQuestionnairePourJSP`, `modalQuestionnaireLiveJSP`, `repondreQuestionnaireLiveJSP`, `finaliserQuestionnairePourJSP`, `renderParentPlanning`, `countMois`

## PLANNING PARENT — vue Agenda (liste) · ligne 19113

Fonctions : `renderAgendaParent`, `fmtCourt`, `modalJourParent`

## SORTIES : présent / absent et covoiturage · ligne 19240

Fonctions : `nouveauCodeSortie`, `veilleDe`, `sortieCloturee`, `peutVoirReponses`, `sortieErreurTexte`, `pluriel`, `ligneCovoit`, `afficherReponsesFamille`, `modalRepondreSortie`, `opt`, `envoyerReponseSortie`, `val`, `modalReponsesSortie`, `liste`, `relancerSortie`

## UTILITAIRES · ligne 19361

## BILANS ANNUELS · ligne 19365
- ICP dans vue parent

Fonctions : `getBilan`, `renderBilans`, `renderBilanForm`, `setBilanNote`, `saveBilan`, `renderParentBilan`, `moyP`

## LIVRET JSP OFFICIEL (Hérault) — catalogues · ligne 19658
- Écran principal
- Cursus & renseignements (historique année par année)
- Équipe pédagogique
- Dates de séances (dimanches de cours) depuis le Planning
- Programme de l'année (fil d'Ariane) — répartit le référentiel sur les dimanches déjà planifiés
- Supports de cours 2026 (charte SDIS 34)
- Détail d'une case du calendrier (événements + programme du jour)
- Compétences par cycle
- Comportement officiel
- Blocs de compétences INC transversaux
- Grille d'évaluation formative du cycle JSP1
- Grille APS
- Commentaires & signatures finales

Fonctions : `renderResponsableSectionSelect`, `cycleKey`, `renderLivret`, `renderLivretGo`, `getLivretCursus`, `addLivretCursusRow`, `updateLivretCursusField`, `deleteLivretCursusRow`, `renderLivretCursus`, `getEquipePedagogique`, `getOrganigrammeMembresListe`, `getOrganigrammeMembresAvecGrade`, `equipePersonneChanged`, `splitNomComplet`, `renderLivretEquipe`, `saveEquipePedagogique`, `findLatestEquipe`, `getDimanchesCours`, `renderDateCoursSelect`, `lienDrive`, `getSupport2026`, `getLienCours`, `getDimanchesCoursPourCycle`, `getProgrammeAnnuelCycle`, `renderProgrammeAnnuel`, `modalProgrammeAnnuel`, `modalCaseJour`, `getLivretConn`, `renderLivretCompetences`, `saveLivretCompetences`, `getLivretComportement`, `renderLivretComportementTab`, `saveLivretComportement`, `getBlocINCVal`, `setBlocINCVal`, `getBlocEval`, `saveBlocEval`, `renderLivretBlocsINC`, `getJSP1Eval`, `setJSP1EvalRating`, `saveJSP1EvalMeta`, `renderLivretJSP1Eval`, `getAPS`, `setAPSVal`, `saveAPSEvaluateur`, `renderLivretAPS`, `getLivretFinal`, `saveLivretFinal`, `renderLivretFinal`

## LIVRET JSP — EXPORT PDF · ligne 20839
- Page de garde / renseignements administratifs
- 4 cycles
- Grille d'évaluation formative JSP1
- Blocs de compétences INC
- APS
- Commentaires & signatures finales

Fonctions : `pdfLivretTable`, `lineH`, `cellLines`, `rowHeight`, `drawRow`, `genererLivretPDF`, `pageHeader`

## NOTIFICATIONS EMAIL · ligne 21075

## ENVOI IDENTIFIANTS (groupé, par email) · ligne 21078

Fonctions : `renderEnvoiIdentifiants`, `waNumero`, `carteContexte`, `carteTexte`, `carteImageCharger`, `carteDessiner`, `rr`, `champ`, `carteIdentifiants`, `carteRafraichir`, `carteBlob`, `cartePartager`, `carteWhatsApp`, `carteTelecharger`, `carteCopier`, `carteNouveauMdp`, `toggleTousDestinataires`, `apercuEnvoiIdentifiants`, `lancerEnvoiIdentifiants`, `sendEmailParent`, `notifierAbsence`, `notifierComportement`, `notifierResultat`, `showNotifToast`

## GÉNÉRATION PDF JSP · ligne 21480

## ORGANIGRAMME · ligne 21485

Fonctions : `getOrganigrammeDefault`, `getOrganigramme`, `renderOrganigramme`, `cardHTML`, `dessinerLiensOrganigramme`, `center`, `drawLine`, `modalOrganigrammeHonoraire`, `saveOrganigrammeHonoraire`, `modalOrganigrammeNode`, `saveOrganigrammeNode`, `deleteOrganigrammeNode`, `modalAjouterPoste`, `ajouterPosteOrganigramme`, `resetOrganigramme`, `genererOrganigrammePDF`, `cardHTML`, `dessinerLiensPDF`

## SUBVENTIONS — Dossier annuel mairie de Cruzy · ligne 21848
- Stats globales
- Tableau de synthèse
- Section ICP détaillée
- Planning
- HEADER
- FICHE JSP
- STATS ABSENCES
- NOTE COLORS
- SECTIONS BILAN
- ASSIDUITÉ & CULTURE
- ICP JSP
- OBJECTIFS
- RÉSULTATS
- FOOTER

Fonctions : `getBureauDepuisOrganigramme`, `splitNom`, `trouverPoste`, `syncBureauDepuisOrganigramme`, `resyncBureauDepuisOrganigrammeUI`, `getSubventionsDefault`, `getSubventionsData`, `getSubventionAnnee`, `renderSubventions`, `oui_non`, `niceSaisonSuivante`, `lireRadio`, `saveSubventionAnnee`, `modalSubventionInfosFixes`, `saveSubventionInfosFixes`, `modalAnimationHebdo`, `saveAnimationHebdo`, `supprimerAnimationHebdo`, `modalAnimationPonctuelle`, `saveAnimationPonctuelle`, `supprimerAnimationPonctuelle`, `genererSubventionPDF`, `ouiNon`, `genererBilanAnnuelPDF`, `fmtDate`, `noteColor`, `noteBg`, `noteGlobaleICP`, `genererBilanFinancePDF`, `fmtEUR`, `fmtDate`, `genererPDFJSP`, `getNoteColor`, `addSectionHeader`, `addItem`, `icpMoy`, `addTextBlock`

## GESTION MOTS DE PASSE · ligne 23082
- Voir un mot de passe (admin uniquement : seul l'admin reçoit les mots de passe du serveur)

Fonctions : `renderChangeMdp`, `changerMdpParent`, `renderAdminMdp`, `mdpVoirHtml`, `mdpVoir`, `changerMdpAdmin`, `resetMdpParent_go`

## EXPORT EXCEL · ligne 23240

Fonctions : `renderExport`, `downloadXLSX`, `exportListingJSP`, `exportAbsences`, `exportResultats`, `exportBilanComplet`

## FEUILLE D'APPEL PDF · ligne 23445
- HEADER
- INFOS SÉANCE
- LÉGENDE STATUTS
- TABLEAU
- SIGNATURES
- FOOTER

Fonctions : `renderFeuilleAppel`, `genererFeuilleAppelPDF`

## FEUILLE D'APPEL IMPRIMABLE · ligne 23656

Fonctions : `renderFeuilleAppel`, `genererApercu`, `imprimerFeuilleAppel`

## MESSAGERIE · ligne 23757

Fonctions : `getMessages`, `renderMessagerie`, `envoyerMessage`, `envoyerMessageEmail`, `accuserReception`, `renderParentMessages`, `countUnreadMessages`

## MODE SOMBRE · ligne 23961

Fonctions : `toggleDarkMode`, `initDarkMode`

## HISTORIQUE MULTI-SAISONS · ligne 23981

## SUIVI DES CONNEXIONS · ligne 23984

Fonctions : `fmtDateHeure`, `joursDepuis`

## ASSIDUITÉ NUMÉRIQUE : mesure côté famille + tableau de bord du chef de section · ligne 23998
- Tableau de bord

Fonctions : `suiviNoter`, `suiviTitreCours`, `suiviDemarrer`, `suiviEnvoyerTemps`, `suiviDuree`, `suiviMoisCle`, `suiviMoisLibelle`, `suiviListeMois`, `suiviSurNote`, `suiviMoisRang`, `suiviEtatQuestionnaires`, `suiviReponsesEntree`, `suiviClasseCo`, `suiviPoints`, `suiviClasser`, `suiviInitiales`, `suiviPodiumHtml`, `col`, `suiviSectionsHtml`, `suiviPassageHtml`, `rep`, `suiviPct`, `suiviBadgesCalc`, `suiviBadgesHtml`, `parentBadgesHtml`, `suiviRelances`, `suiviDerniereRelance`, `suiviAutoActualiser`, `suiviHeure`, `suiviAlertesHtml`, `ligne`, `suiviRelancer`, `suiviRelanceEnvoyer`, `suiviDefiHtml`, `suiviRateesHtml`, `suiviCourbeHtml`, `X`, `suiviVueBoutons`, `suiviChangerVue`, `suiviSemaine`, `suiviSemaineHtml`, `lbl`, `suiviSynthese`, `suiviSyntheseHtml`, `k`, `suiviPanneauBilan`, `suiviBilanCharger`, `suiviPrefillBilan`, `suiviBilanMensuelPDF`, `renderSuiviNumerique`, `suiviChargerDonnees`, `suiviChargerDonnees2`, `suiviLignes`, `suiviHtml`, `chip`, `kpi`, `suiviFiltrer`, `renderSuiviRecharger`, `suiviDetail`, `jour`, `suiviExporter`

## RÈGLEMENT INTÉRIEUR · ligne 24480
- Pièces jointes d'un événement (images ou PDF déposés dans le stockage « planning-images »)

Fonctions : `getTexteReglement`, `renderReglement`, `modalEditerReglement`, `sauverNouveauReglement`, `validerReglement`, `renderConnexions`, `ligneCompte`, `renderHistorique`, `lienPieceJointe`, `piecesJointesEvt`, `piecesJointesEvtHtml`, `showEvtDetail`, `deleteItem`, `openModal`, `openModalWide`

## COMPTES SPÉCIAUX — gestion (admin) · ligne 24877

Fonctions : `renderComptesSpeciaux`, `badge`, `ouvrirModalCompteSpecial`, `enregistrerCompteSpecial`, `supprimerCompteSpecial`

## HABILLEMENT · ligne 25002

## ICP JSP · ligne 25005

## BARÈME ICP — basé sur le barème officiel · ligne 25023
- Graphe de progression en courbes

Fonctions : `calculerNoteICP`, `suggererNoteICP`, `appliquerNoteSuggereeICP`, `recalculerToutesNotesICP`, `getICP`, `getTopICP`, `renderTopICP`, `renderICP`, `renderICPJsp`, `moyPeriode`, `noteGlobale`, `xPt`, `yPt`, `saveICPField`, `printICPFiche`, `moyPeriode`, `printICPTableau`, `moyPeriode`

## STOCK HABILLEMENT · ligne 25603

Fonctions : `getStockQte`, `setStockQte`, `getBesoinsArticle`, `calculerManquesHabillement`, `renderStockHabillement`, `exportStockHabillementExcel`

## COMMANDES HABILLEMENT · ligne 25769

Fonctions : `incrementStockQte`, `modalGenererCommande`, `renderCmdLignesBody`, `toggleCmdLigne`, `updateCmdLigneQte`, `removeCmdLigne`, `updateCmdAddTailles`, `addCmdLigneManuelle`, `saveCommandeHabillement`, `statutCommandeHabillement`, `renderCommandesHabillement`, `puce`, `toggleCommandeLigneRecue`, `etatCommandeHabillement`, `deleteCommandesRecuesHabillement`, `deleteCommandeHabillement`, `printCommandeHabillement`, `exportCommandeHabillementExcel`

## FINANCE · ligne 26066
- RIB de la section

Fonctions : `peutRIB`, `ribErreurTexte`, `ribRpc`, `ribCharger`, `ribNomFichier`, `ribCarteHtml`, `ribTelecharger`, `ribEnvoyer`, `ribModalRemplacer`, `ribDeposer`, `getFinanceSaison`, `getSoldeAnterieur`, `setSoldeAnterieur`, `renderFinance`, `fmtEUR`, `modalSoldeAnterieur`, `modalFinanceLigne`, `saveFinanceLigne`, `deleteFinanceLigne`, `exportFinanceExcel`, `renderHabillement`, `badgeStatut`, `val`, `modalHabillement`, `v`, `saveHabillement`, `deleteHabillement`

## MOUVEMENTS HABILLEMENT (historique) · ligne 26717
- BANDEAU TRICOLORE
- EN-TÊTE DOCUMENT
- BLOC JSP
- TABLEAU FOURNITURES
- STATUT
- REMARQUES
- SIGNATURES
- PIED

Fonctions : `habTypeLabel`, `modalMouvementHabillement`, `updateMvtTailleOptions`, `saveMouvementHabillement`, `deleteMouvementHabillement`, `renderMouvementsHabillement`, `printFicheMouvementsHabillement`, `printFicheHabillement`, `row`, `printTableauHabillement`, `closeModal`

## INSCRIPTIONS EN LIGNE (page publique inscription.html) · ligne 27225
- Partage WhatsApp du QR code d'inscription : image (QR + blason + lien) + message
- Dossier d'inscription papier : envoi aux nouveaux JSP 1, au cas par cas (jamais automatique)
- Dossier prérempli, pièces reçues et relance des familles (envois toujours manuels)
- Relance des pièces manquantes
- Dossier prérempli (PDF de l'appli + texte posé aux bons endroits)
- Dossier d'une demande
- E-mail « candidature retenue » : préparé, relu et envoyé à la main (jamais automatique)

Fonctions : `inscCle`, `inscPeutVoir`, `inscAppel`, `inscRafraichirEcran`, `inscCharger`, `inscMajBadgeLocal`, `inscMajBadge`, `inscEnregistrerCle`, `inscLienPublic`, `inscAge`, `inscNbPieces`, `inscDateHeure`, `renderInscriptions`, `nb`, `onglet`, `inscQRAvecLogo`, `inscDessinerQR`, `inscCopierLien`, `inscImprimerAffiche`, `inscTextePartage`, `inscImageQR`, `inscPartagerWhatsApp`, `inscWhatsAppTexte`, `dossierInscPerso`, `dossierInscLien`, `dossierInscJSP`, `dossierInscEtatTexte`, `renderDossierInscCarte`, `dossierInscDeposer`, `dossierInscRevenir`, `dossierInscCopierLien`, `dossierInscMarquer`, `dossierInscAnnuler`, `dossierInscMessage`, `dossierInscEmail`, `dossierInscEnvoyerEmail`, `dossierInscTexteWhatsApp`, `dossierInscWhatsApp`, `dossierInscOuvrirWA`, `dinscInscription`, `dinscPieces`, `dinscManquantes`, `dinscPrecharger`, `dinscModalPieces`, `dinscPiecesEnregistrer`, `dinscDepuisRH`, `dinscTexteRelance`, `dinscRelancer`, `dinscRelanceWA`, `dinscRelanceEmail`, `dinscRelanceNoter`, `dinscDonnees`, `dinscPrerempli`, `propre`, `ecrire`, `cocher`, `dinscPrerempliTelecharger`, `dinscPrerempliPartager`, `inscChangerConfig`, `inscOuvrir`, `ouiNon`, `ligne`, `titre`, `vide`, `inscMajPieces`, `inscEnregistrerNote`, `inscLoginFamille`, `inscSansAccent`, `inscValider`, `telDe`, `contact`, `inscModalEmailRetenue`, `inscModalEmailRefus`, `inscModalEmail`, `inscEnvoyerEmail`, `inscRefuser`, `inscRemettre`, `inscSupprimer`

# revision.html : 5 sections, 125 fonctions

## CONTENU — doctrine nationale, adaptée au contexte de l'Hérault. · ligne 292
- Référentiels départementaux SDIS 34
- SUAP : recommandations techniques SDIS 34 (2025)
- Cours JSP SDIS 34
- Doctrine nationale

Fonctions : `Q`

## MANŒUVRES — bibliothèque construite à partir des référentiels SDIS 34 · ligne 4544
- SUAP (RT SUAP 2025, SDIS 34)

## Moteur · ligne 4963
- Thèmes (base + imports)
- Statistiques
- Mini-markdown
- Recherche

Fonctions : `$`, `esc`, `norm`, `normAligned`, `stem`, `tokens`, `shuffle`, `toast`, `go`, `pct`, `buildThemes`, `themeOf`, `allQuestions`, `today`, `markDay`, `streak`, `record`, `mastery`, `errors`, `dueCards`, `inline`, `md`, `close`, `plain`, `countMap`, `buildIndex`, `queryTokens`, `matchMap`, `scoreDoc`, `search`, `hl`, `highlightDom`, `bestLines`

## Vues · ligne 5140
- Quiz
- Examen blanc
- Flashcards
- Progrès
- Réglages

Fonctions : `themeCard`, `viewHome`, `ficheItem`, `viewTheme`, `viewFiche`, `viewSearch`, `run`, `startQuiz`, `fmt`, `tick`, `viewQuiz`, `pick`, `next`, `finishQuiz`, `viewResults`, `viewExam`, `startFlash`, `viewFlash`, `flip`, `rate`, `viewProgress`, `modal`, `close`, `esc_`, `ask`, `showJson`, `importText`, `validateImport`, `viewMore`, `applyTheme`

## MODULE MANŒUVRES : générateur, mises en situation, planning et suivi · ligne 5597
- Fiche de manœuvre générée
- Mise en situation
- Planning et suivi
- Routeur
- Schémas (SVG, couleurs du thème)
- Mises en situation SUAP (RT SUAP 2025)
- Question du jour
- Points à valider (formateurs)
- Impression / export A4

Fonctions : `niv`, `loadLocal`, `initCaps`, `finish`, `onDataChange`, `dbErr`, `saveDoc`, `deleteDoc`, `canWrite`, `fillNames`, `copyText`, `fallback`, `saveFile`, `fmtDate`, `modeBadge`, `defCtx`, `suapAge`, `buildFicheSuap`, `sub`, `suggestAttaque`, `alimReco`, `buildFiche`, `sub`, `ficheText`, `manTabs`, `viewManLib`, `viewManFiche`, `sel`, `out`, `rnd`, `newSituation`, `sitText`, `modelSmes`, `viewManSit`, `seanceCard`, `viewPlanList`, `viewPlanForm`, `viewPlanDetail`, `mark`, `viewSuivi`, `csv`, `viewMan`, `SVGT`, `sBuilding`, `sEngin`, `sFeu`, `sDot`, `newSuapSituation`, `suapSub`, `viewSuapSit`, `hashStr`, `seededShuffle`, `qdjQuestion`, `qdjCard`, `bindQdj`, `viewValider`, `save`, `printHtml`, `printNow`, `exportA4`, `render`

# inscription.html : 1 sections, 21 fonctions

## Début du fichier (HTML et CSS) · ligne 1
- En-tête
- Progression
- Blocs
- Communes du secteur de la section
- Âge minimum : 13 ans au plus tard le 31 janvier de l'année de rentrée (rentrée en janvier)
- Navigation
- Vérification
- Photo (réduite avant envoi)
- Données
- Brouillon local (si la page se recharge sur le téléphone)
- Envoi
- Démarrage

Fonctions : `$`, `val`, `radio`, `chiffres`, `emailOk`, `anneeRentree`, `dateLimiteNaissance`, `ageOk`, `afficherEtape`, `montrerAlerte`, `masquerAlerte`, `champVide`, `verifierEtape`, `majPhoto`, `rep`, `collecter`, `esc`, `dateFr`, `remplirRecap`, `sauverBrouillon`, `restaurerBrouillon`

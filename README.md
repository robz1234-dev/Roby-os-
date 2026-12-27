# RobyOS

RobyOS est une **app iOS de personnalisation style iOS 18**, faite pour Roby et son iPhone 11.

> **Important, en toute honnêteté : RobyOS n’est ni un système d’exploitation, ni une ROM.**
> C’est une application SwiftUI plein écran qui tourne **par-dessus le vrai iOS** installé sur l’iPhone.
> Elle ne remplace pas iOS, ne le modifie pas et ne peut pas le faire : un fichier `.ipa` est un package d’application, pas un système.
> De même, l’**IPA Installer** installe les apps **dans RobyOS uniquement** (simulation) : il ne peut pas installer d’IPA sur le vrai écran d’accueil iOS — pour ça, ça reste **SideStore**.
> Le « jailbreak Dopamine » est aussi une **simulation** (badge affiché) : aucun exploit réel, ça ne jailbreake pas l’iPhone, et les tweaks ne changent que RobyOS.

## Version 4.0 — retour à la V1, en beaucoup plus grand

À la demande de Roby (« reprend la version v1 et rajoute plus d’app et plus de tweak
et plus de jeu de jailbreak et reprend les icon de la v1 ») :

- **Icônes 100 % V1** : carré arrondi dessiné en SwiftUI, dégradé 2 couleurs + SF Symbol
  (symbole sombre pour Photos/Notes/Calendrier), partout : grille, Dock, Spotlight,
  multitâche, notifications, widgets, exemples de l’IPA Installer. **Aucune image PNG
  d’icône d’app, aucun base64** : le système d’artworks PNG de la 3.0 (qui avait cassé
  l’accueil) est entièrement retiré du code et du build. Seule l’icône de l’app RobyOS
  elle-même reste générée par `GenerateIcon.py`, et l’IPA Installer affiche toujours la
  vraie icône extraite d’un `.ipa` importé. Ce ne sont **pas** les icônes Apple copiées.
- **Accueil style V1, fiable sur iPhone 11** : fonds dégradés V1 (Océan, Nuit violette,
  Forêt, Mono, Coucher de soleil), widget horloge + widget batterie façon V1, grille
  4 colonnes toujours visible avec noms, Dock normal 4 apps, 3 pages d’apps +
  Bibliothèque, points de pagination, pas de fausse barre de statut, petite pilule
  Dynamic Island discrète, boutons compacts. Boot, écran verrouillé, centre de contrôle
  (torche et luminosité réelles), Spotlight, multitâche et jiggle conservés.
- **30 apps** (21 avant + 9 nouvelles) : les 9 de la V1 (Notes, Calculatrice, Horloge,
  Météo, Photos, Safari, Messages, Réglages, Téléphone), Dopamine, Tweaks, Musique,
  App Store simulé, Santé, Cartes, Fichiers, Rappels, Calendrier, Appareil photo, Mail,
  IPA Installer, et les nouvelles **Jeux, Contacts, Podcasts, Livres, Bourse (argent
  virtuel), Maison (simulée), Raccourcis, Traduire, Boussole (simulée)** — interactions
  réelles et données locales sauvegardées, aucune API externe.
- **App Jeux : 6 jeux vraiment jouables**, records persistés : Snake (flèches + glisser),
  Morpion contre l’IA, Memory (6 paires), Tape-taupe (30 s), Pierre-papier-ciseaux,
  Devine le nombre (1–100).
- **23 tweaks** (10 avant + 13 nouveaux), chacun avec un effet réel et visible dans
  RobyOS : icônes rondes/carrées/mini/géantes/inclinées, grille 5 colonnes, Dock
  invisible/flottant/arc-en-ciel, ombres néon, noms jaunes, sans noms, fond étoilé,
  pluie de cœurs, fond flouté, horloge géante, badges partout, mode nuit forcé,
  thème néon, fond vivant, rebond, jiggle permanent, barre néon. Désinstaller un
  tweak retire son effet ; les réglages existants (mêmes clés) sont conservés.
- **Jailbreak simulé enrichi** : séquence Dopamine (logs, respring, état persisté),
  magasin Tweaks façon Sileo avec **onglets Paquets / Sources / Installés / Terminal**,
  3 sources simulées activables/désactivables, et un **terminal simulé** qui répond
  (`aide`, `ls`, `tweaks`, `version`, `date`, `echo`, `neofetch`…). Toujours badgé
  simulation, aucun vrai exploit, aucune instruction de vrai jailbreak.
- **Données de Roby préservées** : même bundle ID `com.roby.robyos`, mêmes clés de
  réglages (fond, nom, notes, tweaks installés, état Dopamine, apps IPA installées) :
  installer la 4.0 par-dessus l’ancienne version conserve tout.

Note technique : les anciens fichiers d’icônes images (`IconesData.swift`,
`GenerateIcons.py`, anciens `Icone*.imageset`) restent présents dans le dépôt mais
**inutilisés** (retirés des sources, des ressources et des scripts du `Project.yml`) ;
les supprimer un par un via l’intégration déclencherait un build complet par fichier.
Le catalogue d’assets du build est maintenant `IconeApp.xcassets` (icône RobyOS seule).

## Historique rapide

- **3.0.1** : accueil réparé après le bug des icônes PNG invisibles de la 3.0.
- **3.0** : boot spectaculaire, assistant de configuration, Spotlight, multitâche,
  Bibliothèque d’apps, IPA Installer qui lit vraiment un `.ipa` importé (nom, version,
  icône extraite) et l’installe dans RobyOS uniquement.
- **2.0** : Dopamine simulé + Tweaks, 9 apps de plus, animations façon iOS, icône d’app.
- **1.0** : 9 mini-apps, icônes dessinées dégradé + symbole, fonds dégradés, widgets.

Visuels originaux inspirés des interfaces connues, aucun asset officiel copié.
Interface en français, aucune dépendance externe. Cible : iOS 17 minimum.

## Build

Projet généré avec [XcodeGen](https://github.com/yonaskolb/XcodeGen) depuis `Project.yml` :

```bash
brew install xcodegen
xcodegen generate
open RobyOS.xcodeproj
```

L’icône d’app RobyOS est régénérée avant chaque build par `GenerateIcon.py`
(Python pur, aucune dépendance), branché en pre-build dans `Project.yml`.

Le workflow GitHub Actions (`.github/workflows/ios.yml`) compile l’app sur macOS et
produit un artefact **RobyOS-IPA** contenant `RobyOS.ipa`.

## Installation sur l’iPhone

L’IPA produit par GitHub Actions est **non signé** : il ne s’installe pas tel quel.

1. Télécharge l’artefact `RobyOS-IPA` depuis l’onglet **Actions** du repo, puis dézippe-le pour obtenir `RobyOS.ipa`.
2. Signe et installe l’IPA avec **SideStore** (ou AltStore) sur l’iPhone, par-dessus l’ancienne version pour garder les données.
3. Avec un compte Apple gratuit, la signature dure **7 jours** ; SideStore peut la renouveler automatiquement sur l’iPhone.

Aucun entitlement spécial n’est nécessaire pour RobyOS.

## Identité

- Nom : RobyOS
- Bundle ID : `com.roby.robyos`
- Version : 4.0

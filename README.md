# RobyOS

RobyOS est une **app iOS de personnalisation style iOS 18**, faite pour Roby et son iPhone 11.
Objectif de la 3.0 : que la personne se dise « wow, si c'était une vraie ROM… ».

> **Important, en toute honnêteté : RobyOS n’est ni un système d’exploitation, ni une ROM.**
> C’est une application SwiftUI plein écran qui tourne **par-dessus le vrai iOS** installé sur l’iPhone.
> Elle ne remplace pas iOS, ne le modifie pas et ne peut pas le faire : un fichier `.ipa` est un package d’application, pas un système.
> De même, l’**IPA Installer** installe les apps **dans RobyOS uniquement** (simulation) : il ne peut pas installer d’IPA sur le vrai écran d’accueil iOS — pour ça, ça reste **SideStore**.
> Le « jailbreak Dopamine » est aussi une **simulation** : aucun exploit réel, ça ne jailbreake pas l’iPhone.

## Correctif 3.0.1 — écran d'accueil réparé

D'après la capture de Roby sur iPhone 11 : les icônes images étaient invisibles
(les PNG générés pendant le build arrivaient trop tard pour le catalogue d'assets),
les widgets géants se chevauchaient, le dock était une pilule vide et une fausse
barre de statut doublait la vraie. Corrigé : artworks d'icônes embarqués dans le
code avec repli dessiné, un seul widget large aligné sur la grille 4 colonnes,
dock normal avec 4 apps, boutons compacts, fausse barre de statut supprimée,
Dynamic Island simulée réduite en petite pilule sous l'encoche.

## Nouveautés de la version 3.0 — effet « vraie ROM »

- **Boot spectaculaire** : logo RobyOS qui se forme avec particules, lettres animées, barre de chargement système.
- **Assistant de configuration** au premier lancement, façon premier démarrage : « Bonjour » multilingue animé, choix de langue, Wi-Fi simulé, Face ID simulé, choix du fond d’écran, nom. Bouton **« Refaire la configuration »** dans Réglages (données conservées).
- **Écran verrouillé premium** : heure géante réelle, widgets (horloge analogique vivante, météo), notifications empilées, boutons torche (réelle) et appareil photo.
- **Icônes « vraies images »** : artworks PNG originaux et détaillés pour chaque app (dégradés, reflets, glyphes dessinés), générés par `GenerateIcons.py` (Python pur) en pre-build et embarqués en `Assets.xcassets`. Ce ne sont **pas** les icônes officielles Apple copiées.
- **IPA Installer** (façon TrollStore/SideStore, badge simulation) :
  - **Importe un vrai fichier `.ipa`** via le sélecteur de fichiers iOS et le **lit réellement** : décompression zip en Swift pur, parsing de `Payload/*.app/Info.plist` (nom, bundle ID, version) et **extraction de la vraie icône** de l’app.
  - Écran d’installation animé (signature simulée, progression, logs), puis l’app apparaît sur l’écran d’accueil RobyOS (page Bibliothèque) avec son icône extraite et s’ouvre sur un écran simulé élégant.
  - Liste des IPA installés persistante, désinstallation possible, bibliothèque d’exemples intégrée (Dolphy, Neon Drift, Subway Runner).
- **Spotlight** avec recherche d’apps fonctionnelle (apps RobyOS + apps installées), **centre de notifications**, **multitâche** (cartes d’apps récentes), **Bibliothèque d’apps** par catégories (3e page).
- **Dynamic Island simulée** (musique, ondes animées, tap pour déplier), **fond d’écran Aurora animé** par défaut, **sons système synthétisés** (clics, déverrouillage, installation), **haptique** sur les actions clés, widgets vivants, batterie et heure réelles.

## Déjà présent (2.0 et avant)

- **Icône d’app RobyOS** 1024×1024 (dégradé, grand « R »), générée par `GenerateIcon.py`.
- Écran d’accueil style iOS 18 : grille d’icônes, Dock, widgets, fonds d’écran au choix.
- **Animations façon vrai iOS** : ouverture d’app en zoom élastique, jiggle en appui long, centre de contrôle en spring, apparition en cascade.
- Centre de contrôle : torche réelle, luminosité réelle, bascules avion / Wi-Fi / Bluetooth simulées.
- Mini-apps fonctionnelles (données locales sauvegardées) : Notes, Calculatrice, Horloge, Messages, Météo, Photos, Safari (vrai web), Téléphone, Musique, App Store simulé, Santé, Cartes, Fichiers, Rappels, Calendrier, Appareil photo simulé, Mail.
- **Dopamine simulé** (badge « SIMULATION ») : bouton Jailbreak, logs, respring simulé, état sauvegardé.
- **Tweaks** façon Sileo : 10 tweaks installables avec effet réel sur RobyOS (thème Néon, icônes rondes, Dock invisible/flottant, rebond, fond vivant, sans noms, icônes géantes, barre néon, jiggle permanent).

Visuels originaux inspirés des interfaces connues, aucun asset officiel copié. Interface en français, aucune dépendance externe. Cible : iOS 17 minimum.

## Build

Projet généré avec [XcodeGen](https://github.com/yonaskolb/XcodeGen) depuis `Project.yml` :

```bash
brew install xcodegen
xcodegen generate
open RobyOS.xcodeproj
```

L’icône d’app et les icônes des apps sont régénérées automatiquement avant chaque build par `GenerateIcon.py` et `GenerateIcons.py` (Python pur, aucune dépendance), branchés en pre-build dans `Project.yml`.

Le workflow GitHub Actions (`.github/workflows/ios.yml`) compile l’app sur macOS et produit un artefact **RobyOS-IPA** contenant `RobyOS.ipa`.

## Installation sur l’iPhone

L’IPA produit par GitHub Actions est **non signé** : il ne s’installe pas tel quel.

1. Télécharge l’artefact `RobyOS-IPA` depuis l’onglet **Actions** du repo, puis dézippe-le pour obtenir `RobyOS.ipa`.
2. Signe et installe l’IPA avec **SideStore** (ou AltStore) sur l’iPhone.
3. Avec un compte Apple gratuit, la signature dure **7 jours** ; SideStore peut la renouveler automatiquement sur l’iPhone.

Aucun entitlement spécial n’est nécessaire pour RobyOS.

## Identité

- Nom : RobyOS
- Bundle ID : `com.roby.robyos`
- Version : 3.0.1

# RobyOS

RobyOS est une **app iOS de personnalisation style iOS 18**, faite pour Roby et son iPhone 11.

> **Important, en toute honnêteté : RobyOS n’est ni un système d’exploitation, ni une ROM.**
> C’est une application SwiftUI plein écran qui tourne **par-dessus le vrai iOS** installé sur l’iPhone.
> Elle ne remplace pas iOS, ne le modifie pas et ne peut pas le faire : un fichier `.ipa` est un package d’application, pas un système.

## Ce qu’il y a dedans (version 2.0)

- **Icône d’app RobyOS** : dégradé bleu/violet/rose style iOS 18, grand « R » blanc et goutte cyan, générée par `GenerateIcon.py` (1024×1024) et intégrée via `Assets.xcassets/AppIcon.appiconset`. Elle apparaît sur l’écran d’accueil de l’iPhone après installation.
- Écran de démarrage RobyOS, puis écran verrouillé avec heure et date réelles (déverrouillage par glissement ou bouton, animation spring).
- Écran d’accueil style iOS 18 sur **2 pages** (glissement latéral, points de pagination) : fond d’écran au choix, grille d’icônes originales, Dock, widgets horloge/date et batterie réelle.
- **Animations façon vrai iOS** : ouverture d’app en zoom élastique, fermeture inverse, icônes qui rebondissent à l’appui, **jiggle en appui long** (mode édition, bouton OK pour sortir), centre de contrôle en spring, apparition des icônes en cascade.
- Centre de contrôle : torche réelle (si l’appareil la permet), luminosité réelle, bascules avion / Wi-Fi / Bluetooth **simulées dans l’app uniquement**.
- Réglages RobyOS : fond d’écran, taille des icônes, nom affiché, page « À propos » — sauvegardés entre les lancements.
- Mini-apps fonctionnelles (données locales, sauvegardées) : Notes, Calculatrice, Horloge (chronomètre + minuteur), Messages simulés, Météo simulée, Photos, Safari simplifié (vrai navigateur web intégré), Téléphone simulé, **Musique** (lecteur simulé), **App Store simulé**, **Santé** (pas + eau), **Cartes** (plan dessiné), **Fichiers**, **Rappels**, **Calendrier**, **Appareil photo simulé**, **Mail** (boîte locale).

## Dopamine et Tweaks : SIMULATION uniquement

> **Le « jailbreak Dopamine » de RobyOS est une simulation à l’intérieur de l’app, rien de plus.**
> Aucun exploit réel, aucune instruction de jailbreak réel : **ça ne jailbreake pas l’iPhone** et ça ne modifie pas le vrai iOS (iOS 27 n’est de toute façon pas compatible avec un vrai jailbreak Dopamine).

- App **Dopamine simulée** (badge « SIMULATION » visible) : interface sombre façon vrai Dopamine avec logo goutte original dessiné en SwiftUI, bouton **Jailbreak**, logs qui défilent, barre de progression, **respring simulé**, état « jailbreaké » sauvegardé dans l’app.
- App **Tweaks** (magasin façon Sileo, débloquée après le jailbreak simulé) : 10 tweaks installables/désinstallables avec **effet réel et immédiat sur RobyOS** — thème Néon Nuit, icônes rondes, Dock invisible, Dock flottant, animations rebond, fond vivant animé, sans noms, icônes géantes, barre néon, jiggle permanent.

Visuels originaux inspirés des interfaces connues, aucun asset officiel copié. Interface en français, aucune dépendance externe. Cible : iOS 17 minimum.

## Build

Le projet est généré avec [XcodeGen](https://github.com/yonaskolb/XcodeGen) à partir de `Project.yml` :

```bash
brew install xcodegen
xcodegen generate
open RobyOS.xcodeproj
```

L’icône PNG est régénérée automatiquement avant chaque build par le script `GenerateIcon.py` (Python pur, aucune dépendance), branché en pre-build dans `Project.yml`.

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
- Version : 2.0

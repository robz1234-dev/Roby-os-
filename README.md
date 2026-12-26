# RobyOS

RobyOS est une **app iOS de personnalisation style iOS 18**, faite pour Roby et son iPhone 11.

> **Important, en toute honnêteté : RobyOS n’est ni un système d’exploitation, ni une ROM.**
> C’est une application SwiftUI plein écran qui tourne **par-dessus le vrai iOS** installé sur l’iPhone.
> Elle ne remplace pas iOS, ne le modifie pas et ne peut pas le faire : un fichier `.ipa` est un package d’application, pas un système.

## Ce qu’il y a dedans

- Écran de démarrage RobyOS, puis écran verrouillé avec heure et date réelles (déverrouillage par glissement ou bouton).
- Écran d’accueil style iOS 18 : fond d’écran dégradé au choix, grille d’icônes originales (SF Symbols), Dock, widgets horloge/date et batterie réelle.
- Centre de contrôle : torche réelle (si l’appareil la permet), luminosité réelle, bascules avion / Wi-Fi / Bluetooth **simulées dans l’app uniquement**.
- Réglages RobyOS : fond d’écran, taille des icônes, nom affiché, page « À propos » — sauvegardés entre les lancements.
- Mini-apps fonctionnelles : Notes (création, édition, suppression, sauvegarde), Calculatrice, Horloge (chronomètre + minuteur), Messages simulés (conversation locale), Météo simulée, Photos (galerie de dégradés originaux), Safari simplifié (vrai navigateur web intégré), Téléphone simulé (aucun vrai appel).

Interface en français, visuels originaux, aucune dépendance externe. Cible : iOS 17 minimum.

## Build

Le projet est généré avec [XcodeGen](https://github.com/yonaskolb/XcodeGen) à partir de `Project.yml` :

```bash
brew install xcodegen
xcodegen generate
open RobyOS.xcodeproj
```

Le workflow GitHub Actions (`.github/workflows/build.yml`) compile l’app sur macOS et produit un artefact **RobyOS-IPA** contenant `RobyOS.ipa`.

## Installation sur l’iPhone

L’IPA produit par GitHub Actions est **non signé** : il ne s’installe pas tel quel.

1. Télécharge l’artefact `RobyOS-IPA` depuis l’onglet **Actions** du repo, puis dézippe-le pour obtenir `RobyOS.ipa`.
2. Signe et installe l’IPA avec **SideStore** (ou AltStore) sur l’iPhone.
3. Avec un compte Apple gratuit, la signature dure **7 jours** ; SideStore peut la renouveler automatiquement sur l’iPhone.

Aucun entitlement spécial n’est nécessaire pour RobyOS.

## Identité

- Nom : RobyOS
- Bundle ID : `com.roby.robyos`
- Version : 1.0

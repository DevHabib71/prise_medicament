# Mes médicaments

Application Flutter de rappel de prise de médicaments. Elle fonctionne hors ligne et les données restent chiffrées sur le téléphone.

> Outil d'organisation. Il ne remplace pas l'avis d'un médecin ou d'un pharmacien.

> [!WARNING]
> **Version en cours de validation.** L'application n'a pas encore été essayée sur un téléphone ni sur un émulateur. Les rappels, leurs boutons, le chiffrement et l'empreinte restent à vérifier. Ne vous y fiez pas pour un traitement réel. Voir le [suivi du cahier des charges](docs/suivi-cahier-des-charges.md).

<p>
  <img src="docs/maquettes/2-tableau-de-bord.png" width="240" alt="Écran Aujourd'hui">
  <img src="docs/maquettes/3-medicaments.png" width="240" alt="Liste des médicaments">
  <img src="docs/maquettes/5-historique.png" width="240" alt="Historique">
</p>

## Ce que fait l'application

| Fonction | Détail |
|---|---|
| Profils | Suivre son traitement et celui d'un proche |
| Médicaments | Nom, dosage, forme, photo de la boîte |
| Planification | Fréquence, heures, dates de début et de fin, consigne de repas, ou prise en cas de besoin |
| Rappels | Notification à l'heure prévue, puis relance 10 minutes après sans réponse |
| Validation | Prendre, reporter ou ignorer, dans l'application ou depuis la notification |
| Historique | Taux d'observance sur 7, 30 ou 90 jours et calendrier |
| Stock | Décompte à chaque prise et alerte avant la rupture |
| Rendez-vous | Rappel la veille à 18 h |
| Export PDF | Récapitulatif à montrer au médecin |
| Confidentialité | Base chiffrée, code PIN, empreinte, masquage des noms dans les notifications |
| Confort | Taille du texte réglable, son et vibration |

L'interface est en français. Le mode aidant n'est pas encore réalisé.

## Installation

### 1. Prérequis

| Outil | Version |
|---|---|
| [Git](https://git-scm.com/downloads) | récente |
| [Flutter](https://docs.flutter.dev/get-started/install) | 3.44 ou plus |
| JDK (pour Android) | 17 ou plus |
| SDK Android | plateforme 36 ; téléphone en Android 8.0 ou plus |
| iOS | macOS avec Xcode et CocoaPods ; iOS 13 ou plus |

Vérifiez votre installation :

```bash
flutter doctor
```

### 2. Récupérer le projet

```bash
git clone https://github.com/DevHabib71/prise_medicament.git
cd prise_medicament
flutter pub get
```

### 3. Lancer sur Android

Activez le **débogage USB** sur le téléphone, branchez-le, puis :

```bash
flutter devices    # le téléphone doit apparaître
flutter run
```

Au premier lancement, **autorisez les notifications et les alarmes**. Sur certains téléphones, il faut aussi désactiver l'économie de batterie pour l'application.

### 4. Créer un fichier APK

```bash
flutter build apk --release
```

Le fichier est créé dans `build/app/outputs/flutter-apk/app-release.apk`. Copiez-le sur le téléphone et ouvrez-le, ou installez-le par USB :

```bash
flutter install
```

Cet APK est signé avec une clé de débogage : il convient aux essais, pas à une publication sur un magasin d'applications.

### 5. Lancer sur iPhone (sur un Mac)

```bash
flutter pub get
open ios/Runner.xcworkspace   # choisir votre équipe de signature dans Xcode
flutter run
```

La version iOS n'a pas encore été compilée.

### Essai dans le navigateur

```bash
flutter run -d chrome
```

Version de démonstration seulement : **aucun rappel** et **données non chiffrées**. N'y saisissez pas de vraies données de santé.

## Développement

```bash
flutter analyze    # analyse du code
flutter test       # tests
```

## Vos données

Elles restent sur le téléphone. Si vous le perdez ou désinstallez l'application, elles sont perdues. Un code PIN oublié ne peut pas être récupéré.

## Documentation

- [Manuel utilisateur](docs/manuel-utilisateur.md)
- [Documentation technique](docs/documentation-technique.md)
- [Suivi du cahier des charges](docs/suivi-cahier-des-charges.md)
- [Maquettes](docs/maquettes)

## Licence

Code sous [licence MIT](LICENSE). La police Roboto fournie dans `assets/fonts` garde sa propre licence ([Apache 2.0](assets/fonts/roboto_license.txt)).

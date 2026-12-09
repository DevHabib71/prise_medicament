# Documentation technique

## Installation

| Besoin | Version |
|---|---|
| Flutter | 3.44 ou plus |
| JDK | 17 ou plus |
| SDK Android | plateforme 36 (Android 8.0 minimum à l'exécution) |
| iOS | macOS avec Xcode et CocoaPods, iOS 13 minimum |

`flutter_local_notifications` est volontairement limité à la version 22 : la 23 exige le SDK Android 37.

Avant publication : créer une clé de signature Android et la configurer dans `android/app/build.gradle.kts` (la version release est encore signée avec la clé de débogage).

## Architecture

```
lib/
  main.dart, app.dart   démarrage, thème, verrouillage, cycle de vie
  models/               entités
  data/                 schéma, ouverture chiffrée, requêtes (Repository)
  services/             calcul des prises, notifications, sécurité, PDF, préférences
  state/app_state.dart  état partagé (Provider)
  ui/                   un fichier par écran
  l10n/app_fr.arb       tous les textes
```

L'interface lit `AppState`, qui s'appuie sur `Repository` et les services. `schedule_engine.dart` et `repository.dart` ne dépendent pas du matériel et sont testés sur PC.

## Version navigateur

Destinée aux essais de l'interface. `data/database_web.dart` utilise SQLite en WebAssembly (fichiers `web/sqlite3.wasm` et `web/sqflite_sw.js`, régénérés par `dart run sqflite_common_ffi_web:setup`), sans chiffrement. `NoNotifications` remplace les rappels.

## Modèle de données

| Table | Colonnes |
|---|---|
| `utilisateur` | id, nom, date_naissance |
| `medicament` | id, utilisateur_id, nom, dosage, forme, photo, stock, seuil_alerte, unites_par_prise |
| `planification` | id, medicament_id, frequence, heures, jours, intervalle_heures, date_debut, date_fin, consigne_repas, valide_depuis, genere_jusqua |
| `prise` | id, planification_id, date_heure_prevue, statut, date_heure_reelle, reporte_a, quantite_deduite |
| `rendez_vous` | id, utilisateur_id, medecin, date_heure, lieu, note |

Les suppressions sont en cascade.

### Règles métier

- Les prises sont créées à l'avance sur 31 jours, jamais avant la création de la planification.
- Modifier les horaires recrée les prises à venir et conserve le passé.
- Le stock est décompté dans la même transaction que la validation ; valider deux fois ne décompte qu'une fois ; annuler restitue la quantité réellement retirée.
- Observance = prises effectuées / prises attendues. Une prise sans réponse compte comme manquée après 1 heure.

## Rappels

- Chaque prise a deux notifications : à l'heure prévue et 10 minutes après. Valider annule les deux.
- Les boutons « Prise », « Reporter 15 min » et « Ignorer » sont traités dans un isolat d'arrière-plan.
- Android restaure les alarmes après redémarrage (`ScheduledNotificationBootReceiver`).
- Fenêtre glissante : 100 prises sur Android, environ 30 sur iOS (limite système de 64 notifications), 31 jours au plus. Elle est renouvelée à chaque ouverture ou retour dans l'application ; une notification invite à l'ouvrir avant épuisement.
- Rendez-vous : rappel la veille à 18 h.

## Sécurité

- Base SQLCipher ; clé aléatoire de 256 bits dans le Keystore / Keychain. Les photos sont dans la base.
- Code PIN : seule une empreinte salée et itérée est conservée. Biométrie facultative.
- Sauvegarde automatique Android désactivée.
- Limite connue : pour pouvoir sonner application fermée, le système garde le texte des notifications programmées hors de la base chiffrée. L'option « Masquer le nom des médicaments » évite d'y écrire les noms.

## Ajouter une langue

Copier `lib/l10n/app_fr.arb` en `app_xx.arb`, traduire, lancer `flutter gen-l10n`. Il faut aussi remplacer les `'fr'` codés en dur (formats de dates, `locale` dans `app.dart`, `NotificationService.l10n`).

## Tests

- `test/core_test.dart` : calcul des prises, base, stock, observance.
- `test/screens_test.dart` : rendu des écrans (taille normale et maximale) et export PDF. Avec `--dart-define=CAPTURE=true`, régénère les maquettes.

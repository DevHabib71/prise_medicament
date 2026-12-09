# Suivi du cahier des charges (8 décembre 2026)

« Codé » ne veut pas dire « validé sur téléphone » : aucun essai sur appareil réel ni émulateur n'a encore été fait.

| ID | Fonctionnalité | État |
|---|---|---|
| F01 | Profils | Codé |
| F02 | Gestion des médicaments | Codé |
| F03 | Planification | Codé, calculs testés |
| F04 | Rappels et relance | Codé, **à valider sur téléphone** |
| F05 | Validation de la prise | Codé ; boutons de notification **à valider sur téléphone** |
| F06 | Historique et observance | Codé, testé |
| F07 | Suivi du stock | Codé, testé |
| F08 | Rendez-vous | Codé, rappel à valider |
| F09 | Export PDF | Codé, génération testée |
| F10 | Mode aidant | Non fait (V2) |

## Critères de validation à vérifier sur appareils

- [ ] Rappel à l'heure, application fermée, puis après redémarrage
- [ ] Boutons « Prise », « Reporter », « Ignorer » de la notification, application fermée
- [ ] Une prise validée met à jour l'historique et le stock
- [ ] Tout fonctionne en mode avion
- [ ] Données intactes après fermeture et réouverture
- [ ] Ouverture en moins de 3 secondes
- [ ] Code PIN et empreinte
- [ ] Photo d'une boîte (appareil photo et galerie)
- [ ] Deux appareils Android et un appareil iOS

## Reste à faire

- Essais ci-dessus et corrections
- Build iOS (nécessite un Mac)
- Clé de signature Android et publication
- Choix de sons de notification personnalisés (seul l'activation du son est proposée)

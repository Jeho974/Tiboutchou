# Tiboutchou
Carnet de grossesse en français pour iPhone sous iOS 18 ou ultérieur. Version de développement, non validée pour un usage médical.

## Développement

Sur Mac avec Xcode 16.4 et le simulateur iOS 18.5, installer XcodeGen avec Homebrew puis exécuter `xcodegen generate`. Ouvrir Tiboutchou.xcodeproj et choisir le schéma Tiboutchou. Sans Xcode, `swift test` ne couvre que le calcul Foundation.

[Exécutions et artefacts](https://github.com/Jeho974/Tiboutchou/actions) · [Avancement](PROGRESS.md) · [Confidentialité](PRIVACY.md)

Le workflow de livraison génère une archive non signée, inutilisable directement sur iPhone. Pour une distribution, enregistrer un identifiant unique dans Apple Developer, sélectionner l’équipe dans Signing & Capabilities, reconstruire une archive signée et utiliser Distribute App dans Organizer. Aucune signature automatique ni clé dans ce dépôt.

## Préversion 0.1.0 alpha 1
[Télécharger le projet Xcode, les résultats et l’archive non signée](https://github.com/Jeho974/Tiboutchou/releases/tag/v0.1.0-alpha.1). Le ZIP Tiboutchou-Xcode inclut le projet généré. Les archives automatiques de sources GitHub nécessitent XcodeGen.

[Captures claires](Reports/b59c497/Clair) · [Captures sombres](Reports/b59c497/Sombre) · [Bilan](Reports/b59c497/README.md)

## Interface 0.2
Le projet Xcode produit par le runner de compilation est aussi disponible sur main. Ouvrir Tiboutchou.xcodeproj pour utiliser le schéma partagé. Après une modification de project.yml ou de l’inventaire des sources, lancer `xcodegen generate` puis `bash project-inputs.sh > project-inputs.txt` et versionner les changements du projet. Les runners vérifient cet inventaire avant de réutiliser le projet.

[Préversion 0.2.0 alpha 1](https://github.com/Jeho974/Tiboutchou/releases/tag/v0.2.0-alpha.1) · [Aperçu clair](Reports/0.2/Clair.jpg) · [Aperçu sombre](Reports/0.2/Sombre.jpg) · [Résultats iOS](Reports/0.2/iOS.txt)

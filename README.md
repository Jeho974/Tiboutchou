# Tiboutchou
Carnet de grossesse en français pour iPhone sous iOS 18 ou ultérieur. Version de développement, non validée pour un usage médical.

## Développement

Sur Mac avec Xcode 16.4 et le simulateur iOS 18.5, installer XcodeGen avec Homebrew puis exécuter `xcodegen generate`. Ouvrir Tiboutchou.xcodeproj et choisir le schéma Tiboutchou. Sans Xcode, `swift test` ne couvre que le calcul Foundation.

[Exécutions et artefacts](https://github.com/Jeho974/Tiboutchou/actions) · [Avancement](PROGRESS.md) · [Confidentialité](PRIVACY.md)

Le workflow de livraison génère une archive non signée, inutilisable directement sur iPhone. Pour une distribution, enregistrer un identifiant unique dans Apple Developer, sélectionner l’équipe dans Signing & Capabilities, reconstruire une archive signée et utiliser Distribute App dans Organizer. Aucune signature automatique ni clé dans ce dépôt.

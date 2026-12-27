# Architecture
Core regroupe les calculs Foundation purs, partagés entre SwiftPM et la cible iOS. App contient la présentation SwiftUI, les modèles SwiftData locaux et les traitements propres à iOS. Les vues observent les requêtes locales et délèguent la datation à un modèle de présentation calculé. Aucun serveur requis.

La date de référence est interprétée dans le fuseau enregistré. Les rendez-vous sont des instants absolus. Ne jamais modifier automatiquement le terme pour une grossesse multiple.

Pour un partage futur, prévoir un conteneur iCloud dédié dans Developer, activer CloudKit et les notifications distantes, isoler les données partageables dans une zone privée, utiliser CKShare sur invitation avec révocation, tester deux comptes et déployer le schéma en production. Exclure par défaut journal, photos et mesures.

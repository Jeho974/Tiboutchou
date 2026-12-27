# Reprise
Exécuter gh run list dans le dépôt. Examiner les logs avec gh run view ID --log-failed et récupérer les artefacts avec gh run download ID dans un répertoire hors dépôt. Corriger la première erreur avant de rejouer ios-tests puis ios-screenshots sur main. Contrôler que les captures utilisent le dernier commit applicatif. Les artefacts expirent après cinq jours.

## Prochaine intervention après l’alpha
Partir de main. Lire Reports/b59c497/README.md et PROGRESS.md. Ajouter à UI/Journey.swift un scénario de création de rendez-vous sans rappel puis un scénario d’entrée de journal avec poids et contrôle de suppression. Tester séparément un conteneur SwiftData sur disque temporaire rouvert entre deux lancements. Les captures déjà vérifiées restent accessibles dans Reports/b59c497.

La publication alpha est figée sur deux exécutions contrôlées. Ne pas réutiliser ce workflow pour un autre tag sans réviser la révision, les deux identifiants de runs et le statut des tests. La signature future nécessitera un environnement GitHub protégé, un profil et un certificat gérés avec Secrets, un trousseau temporaire et un export via xcodebuild -exportArchive uniquement depuis le code approuvé.

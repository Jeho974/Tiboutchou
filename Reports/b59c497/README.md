# Bilan de la préversion
La release vise b59c497. Les images du [parcours de contrôle](https://github.com/Jeho974/Tiboutchou/actions/runs/52073020279) proviennent de 48c9aa0 qui modifie uniquement le délai et la vérification des titres dans XCUITest. Même code applicatif. Huit écrans sur iPhone 16 clair et iPhone 16 Pro Max sombre. Tous utilisent des données fictives.

| Vérification | Résultat |
| --- | --- |
| [Compilation et lancement](https://github.com/Jeho974/Tiboutchou/actions/runs/52071328960) | App démarrée dans le simulateur iOS 18.5 |
| [XCTest et XCUITest](https://github.com/Jeho974/Tiboutchou/actions/runs/52071329003) | [12 réussites](iOS.txt), dont 9 tests Foundation également passés sous Linux, 2 tests de persistance et PDF, 1 parcours |
| [Archive](https://github.com/Jeho974/Tiboutchou/actions/runs/52071328394) | ARM64, paquet applicatif de 9 002 606 octets, sans signature |
| [Publication](https://github.com/Jeho974/Tiboutchou/actions/runs/52073712321) | ZIP Xcode, archive, xcresult et SHA-256 |
| Environnement | Runners standard macos-15, Xcode 16.4, XcodeGen, SwiftUI, SwiftData, Charts, SwiftPM pour les tests portables |

Les groupes de fonctions vérifiés par des assertions sont la datation, les durées des congés, l’intégrité du catalogue hebdomadaire, la persistance en mémoire avec suppression, la pagination PDF et la navigation. Cela ne valide pas en entier les modules correspondants. Aucun décompte fiable des fonctionnalités achevées au sens du cahier des charges. La session initiale a pris environ une heure, files d’attente comprises. Pas de mesure des jetons ni du coût CPU.

Le premier contrôle a révélé « Mois 0 », des états vides peu explicites et des boutons trop clairs. Après correction, une capture du guide prise en cours de transition a nécessité une seconde passe. Sur iPhone 16, l’action inférieure de l’agenda peut être partiellement masquée avant défilement. Le bouton supérieur reste disponible. À vérifier sur appareil, avec VoiceOver et très grandes polices.

Les tests ne prouvent ni l’exactitude médicale ni l’exhaustivité des démarches. Le verrouillage, les rappels, l’export réel vers Fichiers, les migrations et la suppression du stockage sur disque nécessitent des essais complémentaires.

# Validation
Swift 6.1 sous Linux, neuf tests XCTest réussis dans Core. Voir Tests/DatingTests.swift. La commande swiftc -frontend -parse contrôle la syntaxe des vues sans résoudre le SDK Apple.

Sur macOS, bash ci.sh tests produit le bundle xcresult. bash ci.sh screenshots dark puis light dans deux répertoires propres permet de comparer les pièces jointes. Vérifier les marges, le clavier, les états vides, VoiceOver et les tailles de texte extrêmes. Examiner aussi refus des permissions, persistance après arrêt, sauvegarde incomplète, migrations, changement de fuseau et suppression avec notifications.

## Premier contrôle du simulateur
Le [run 52069413079](https://github.com/Jeho974/Tiboutchou/actions/runs/52069413079) a validé trois tests unitaires et un parcours XCUITest du commit 30fa8d3. Les cinq images extraites de son xcresult sont sous Reports/30fa8d3. Taille observée 1178 × 2556, mode clair. Aucune coupure évidente aux tailles par défaut. La mention « Mois 0 » est remplacée dans la version suivante. Les états vides du journal et de l’agenda ont reçu une action. Vérifier ces corrections sur les nouvelles captures ainsi que le contraste des libellés, les grandes polices et le mode sombre.

![Première série](Reports/30fa8d3/Apercu.jpg)

## Contrôle en mode sombre
Sur 189ef72, à 20 SA, la jauge affiche 49 %, le mois est 5 et les appels à créer un souvenir ou un rendez-vous sont visibles. Le fond des boutons principaux est trop clair pour le texte blanc. Une correction de teinte est intégrée dans la version suivante.

![Six écrans sombres](Reports/189ef72/Sombre.jpg)

[Les deux jobs du 189ef72](https://github.com/Jeho974/Tiboutchou/actions/runs/52070219301) ont réussi. L’aperçu clair correspond à l’iPhone 16 et le sombre à l’iPhone 16 Pro Max. Le journal et l’agenda ont chacun une action d’ajout accessible sur les deux écrans. La rubrique sous « À venir » demande de faire défiler sur le plus petit modèle. Les champs du profil et les légendes sont à revoir avec Augmenter le contraste.

![Six écrans clairs](Reports/189ef72/Clair.jpg)

## Préversion
Le [bilan final de cette itération](Reports/b59c497/README.md) et les 16 images annotées par leur nom sont conservés dans le dépôt. Les répertoires Clair et Sombre contiennent les PNG extraits des pièces jointes XCUITest.

## Interface 0.2
Le [parcours et les tests sur ARM](https://github.com/Jeho974/Tiboutchou/actions/runs/52077784806) ont réussi après une relance liée à la capacité des runners. 11 tests unitaires et un parcours XCUITest. Les [captures claires](Reports/0.2/Clair.jpg) et [sombres](Reports/0.2/Sombre.jpg) utilisent un profil en mémoire à 20 SA. Le bouton du profil est proche du bord inférieur sur iPhone 16 et accessible par défilement. Les tailles de texte extrêmes et les sous-écrans des outils restent à contrôler. Les captures n’attestent pas le fonctionnement complet de chaque outil.

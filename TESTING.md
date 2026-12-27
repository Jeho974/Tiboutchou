# Validation
Swift 6.1 sous Linux, trois tests XCTest réussis dans Core. Voir Tests/DatingTests.swift. La commande swiftc -frontend -parse contrôle la syntaxe des vues sans résoudre le SDK Apple.

Sur macOS, bash ci.sh tests produit le bundle xcresult. bash ci.sh screenshots dark puis light dans deux répertoires propres permet de comparer les pièces jointes. Vérifier les marges, le clavier, les états vides, VoiceOver et les tailles de texte extrêmes. Examiner aussi refus des permissions, persistance après arrêt, sauvegarde incomplète, migrations, changement de fuseau et suppression avec notifications.

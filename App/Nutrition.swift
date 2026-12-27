import SwiftUI

struct Nutrition: View {
  @State private var search = ""
  private let topics = [
    (
      "Eau et hydratation",
      "Gardez de l’eau à portée de main. C’est la boisson à privilégier tout au long de la journée."
    ),
    (
      "Café, thé et caféine",
      "Ameli recommande de limiter la caféine à 200 mg par jour pendant la grossesse. Pensez à additionner les différentes boissons. La quantité dans une tasse varie selon la préparation."
    ),
    (
      "Alcool",
      "Évitez toute boisson alcoolisée pendant la grossesse, y compris le vin, la bière et les cocktails alcoolisés."
    ),
    (
      "Fruits et légumes",
      "Variez les couleurs au fil des repas. Le repère général est de cinq portions de fruits et légumes par jour."
    ),
    (
      "Calcium et laitages",
      "Le lait et les yaourts apportent du calcium. Choisissez des produits pasteurisés et évitez les produits au lait cru."
    ),
    (
      "Pain et légumes secs",
      "Alternez les féculents, les céréales, le pain et les légumes secs pour diversifier vos repas."
    ),
    (
      "Vitamine B9 et folates",
      "La vitamine B9 est aussi appelée acide folique. Parlez des besoins et de la supplémentation avec votre médecin ou votre sage-femme."
    ),
    (
      "Jumeaux",
      "Une grossesse gémellaire ne nécessite pas de doubler vos portions. Discutez de vos besoins avec l’équipe qui vous suit."
    ),
  ]
  var body: some View {
    let results = topics.filter {
      search.isEmpty || ($0.0 + " " + $0.1).localizedStandardContains(search)
    }
    List {
      if results.isEmpty {
        ContentUnavailableView(
          "Aucune fiche", systemImage: "magnifyingglass",
          description: Text(
            "L’absence de résultat ne garantit pas la sécurité d’un aliment. Demandez conseil à votre équipe."
          ))
      }
      ForEach(results, id: \.0) { topic in
        Section(topic.0) { Text(topic.1) }
      }
      Link(
        "Source · Assurance Maladie",
        destination: URL(
          string:
            "https://www.ameli.fr/assure/sante/devenir-parent/grossesse/grossesse-en-bonne-sante/grossesse-alimentation/alimentation-grossesse"
        )!)
    }.navigationTitle("Alimentation").searchable(text: $search, prompt: "Un aliment, une boisson…")
  }
}

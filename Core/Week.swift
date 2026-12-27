import Foundation

struct Week {
  let age: Int
  let size: String?
  let description: String
  init(_ age: Int, _ size: String?, _ description: String) {
    self.age = age
    self.size = size
    self.description = description
  }
  var source: URL? {
    guard (4...41).contains(age) else { return nil }
    let section = age < 13 ? "1st" : age < 28 ? "2nd" : "3rd"
    return URL(
      string:
        "https://www.nhs.uk/best-start-in-life/pregnancy/week-by-week-guide-to-pregnancy/\(section)-trimester/week-\(age)/"
    )
  }
  static let all: [Week] = [
    Week(
      1, nil,
      "Les semaines d’aménorrhée se comptent depuis le premier jour des dernières règles. Le compteur commence donc avant la conception estimée."
    ),
    Week(
      2, nil,
      "Le décalage de deux semaines entre SA et SG est une convention. Il ne permet pas de retrouver avec certitude le jour de l’ovulation."
    ),
    Week(
      3, nil,
      "À 3 SA, le calendrier indique environ une semaine de grossesse. La datation pourra être précisée pendant le suivi."
    ),
    Week(
      4, "2 mm · graine de pavot",
      "L’embryon se développe dans une poche remplie de liquide qui le protège."),
    Week(
      5, "2 mm · graine de sésame",
      "Les premières structures du visage s’esquissent, notamment au niveau des yeux et du nez."),
    Week(
      6, "6 mm · petit pois",
      "Sur les côtés de l’embryon, de petits bourgeons marquent le début des bras et des jambes."),
    Week(
      7, "1 cm · grain de raisin",
      "La croissance rapide du cerveau explique la place importante de la tête par rapport au corps."
    ),
    Week(8, "1,6 cm · framboise", "La tête se redresse peu à peu et les bras s’allongent."),
    Week(
      9, "2,2 cm · fraise",
      "Les contours de la bouche se précisent. Les paupières recouvrent les yeux."),
    Week(
      10, "3 cm · petit abricot",
      "De brefs mouvements saccadés peuvent être visibles à l’échographie."),
    Week(11, "4,1 cm · figue", "Les doigts et les orteils se séparent progressivement."),
    Week(
      12, "5,4 cm · prune", "Les muscles et les organes internes poursuivent leur développement."),
    Week(
      13, "7,4 cm · pêche",
      "Le fœtus bouge déjà dans l’utérus. Les organes génitaux poursuivent leur différenciation."),
    Week(14, "8,5 cm · kiwi", "La tête s’arrondit. Le corps grandit et ses proportions changent."),
    Week(15, "10,1 cm · pomme", "Un duvet très fin, appelé lanugo, commence à recouvrir la peau."),
    Week(
      16, "11,6 cm · avocat",
      "Les mouvements des muscles du visage peuvent évoquer des mimiques. Ils sont involontaires."),
    Week(17, "12 cm · grenade", "Les yeux peuvent bouger sous les paupières encore fermées."),
    Week(
      18, "14,2 cm · poivron",
      "L’audition et les réflexes liés à la succion et à la déglutition se développent."),
    Week(
      19, "15,3 cm · grosse tomate",
      "Les futures dents définitives se préparent déjà derrière les dents de lait."),
    Week(
      20, "25,6 cm · banane",
      "Le changement de longueur affichée tient en partie à la méthode de mesure. Les jambes sont désormais comprises dans la longueur indicative."
    ),
    Week(
      21, "26,7 cm · carotte",
      "Le poids du bébé dépasse généralement celui du placenta, qui continue d’assurer les échanges."
    ),
    Week(
      22, "27,8 cm · patate douce",
      "Des mouvements respiratoires d’entraînement accompagnent le développement des poumons."),
    Week(
      23, "28,9 cm · mangue",
      "Les bras et les jambes ont gagné en longueur et sont mieux proportionnés au reste du corps."),
    Week(
      24, "30 cm · épi de maïs",
      "Les proportions évoquent celles d’un nouveau-né. La croissance et la maturation se poursuivent."
    ),
    Week(
      25, "34,6 cm · courgette",
      "Un bruit soudain peut entraîner un sursaut ou un mouvement des jambes."),
    Week(26, "35,6 cm · concombre", "Les paupières peuvent commencer à s’ouvrir à cette période."),
    Week(
      27, "36,6 cm · chou-fleur",
      "Le corps s’arrondit pendant que les poumons poursuivent leur maturation."),
    Week(
      28, "37,6 cm · aubergine",
      "Le rythme cardiaque du bébé varie. Son interprétation appartient à l’équipe médicale."),
    Week(
      29, "38,6 cm · courge",
      "La silhouette est bien dessinée. Plusieurs organes continuent encore à mûrir."),
    Week(
      30, "39,9 cm · chou",
      "La vision se précise progressivement. Elle se développera encore après la naissance."),
    Week(
      31, "41,1 cm · noix de coco",
      "Parmi les mouvements possibles, le bébé peut porter ses doigts à la bouche et les sucer."),
    Week(
      32, "42,4 cm · céleri",
      "La prise de poids occupe une place importante dans les prochaines semaines."),
    Week(
      33, "43,7 cm · ananas",
      "Le squelette se consolide. Les os du crâne gardent une certaine souplesse."),
    Week(34, "45 cm · melon", "Dans l’utérus, les jambes peuvent se replier contre le corps."),
    Week(
      35, "46,2 cm · melon jaune",
      "Les réserves de graisse qui se constituent aideront à maintenir la température après la naissance."
    ),
    Week(
      36, "47,4 cm · laitue romaine",
      "La maturation pulmonaire est avancée. Les besoins à la naissance restent individuels."),
    Week(
      37, "48,6 cm · poireau",
      "Les mouvements du visage peuvent ressembler à un sourire ou à un froncement de sourcils."),
    Week(
      38, "49,8 cm · rhubarbe",
      "Le fin duvet apparu plus tôt pendant la grossesse disparaît progressivement."),
    Week(
      39, "50,7 cm · pastèque",
      "Une nouvelle couche renforce la peau qui était auparavant très fine."),
    Week(
      40, "51,2 cm · citrouille",
      "Même si la place se réduit, le bébé doit continuer à bouger selon ses habitudes."),
    Week(
      41, nil,
      "Les mouvements restent importants. L’ordre de grandeur de 3 à 4 kg donné par le NHS ne prédit pas le poids individuel à la naissance."
    ),
    Week(
      42, nil,
      "Si la grossesse se poursuit, contactez votre maternité dès maintenant pour vérifier le suivi prévu. Ne vous fiez pas uniquement à la date estimée."
    ),
  ]
}

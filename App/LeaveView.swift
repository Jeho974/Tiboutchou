import SwiftUI

struct LeaveView: View {
  let p: Profile
  @State var count: Int
  @State private var third = false
  var body: some View {
    let zone = TimeZone(identifier: p.zone) ?? .current
    let term = p.status(.now).due
    let plan = Leave(term: term, babies: count, thirdOrMore: third, zone: zone)
    List {
      Section("Salariés du secteur privé en France") {
        Picker("Bébés attendus", selection: $count) {
          Text("Un").tag(1)
          Text("Deux").tag(2)
          Text("Trois ou plus").tag(3)
        }
        if count == 1 { Toggle("Troisième enfant ou suivant", isOn: $third) }
        LabeledContent("Terme estimé") { Text(term, style: .date) }
      }
      Section("Maternité · \(plan.before + plan.after) semaines") {
        Text("\(plan.before) semaines avant et \(plan.after) après la naissance.")
        LabeledContent("Début théorique") { Text(plan.start, style: .date) }
        LabeledContent("Fin exclusive") { Text(plan.resumption, style: .date) }
        Link(
          "Service Public · maternité",
          destination: URL(string: "https://www.service-public.fr/particuliers/vosdroits/F2265")!)
      }
      Section("Paternité et accueil · \(plan.partnerDays) jours calendaires") {
        Text(
          "Après les 3 jours ouvrables de congé de naissance, les 4 premiers jours calendaires sont obligatoires. La période facultative comprend \(plan.partnerDays-4) jours calendaires."
        )
        Link(
          "Service Public · accueil",
          destination: URL(string: "https://www.service-public.fr/particuliers/vosdroits/F3156")!)
      }
      Text(
        "Simulation de base si la naissance a lieu au terme indiqué. Hors reports, congés supplémentaires, hospitalisation ou accord plus favorable. Confirmez vos dates et droits avec l’employeur et la CPAM ou la CGSS à La Réunion."
      ).font(.footnote)
    }.environment(\.timeZone, zone).navigationTitle("Congés")
  }
}

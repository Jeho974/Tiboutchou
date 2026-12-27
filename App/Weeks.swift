import SwiftUI

struct Weeks: View {
  @State var age: Int
  var body: some View {
    let week = Week.all[age - 1]
    List {
      Section {
        Stepper("\(age) SA", value: $age, in: 1...42).font(.title2.bold())
        Slider(value: Binding(get: { Double(age) }, set: { age = Int($0) }), in: 1...42, step: 1)
          .accessibilityLabel("Semaines d’aménorrhée")
      }
      Section("Au fil des semaines") {
        if let size = week.size {
          Text("≈ \(size)").font(.system(.title2, design: .serif))
          Text(age < 20 ? "Longueur indicative tête-fesses" : "Longueur indicative tête-talons")
            .foregroundStyle(.secondary)
        }
        Text(week.description)
      }
      Section {
        Text(
          "Ces repères généraux ne sont pas les mesures de votre bébé. Si vous sentez moins de mouvements que d’habitude, appelez immédiatement la maternité."
        )
        if let source = week.source { Link("Source · NHS (anglais)", destination: source) }
        NavigationLink("Questions pour mon équipe") { Checklist(kind: "Questions") }
      }
    }.navigationTitle("Semaine par semaine")
  }
}

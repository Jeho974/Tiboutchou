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

struct Reverie: View {
  @State private var scale = 1.0
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        Text("La fin de grossesse").font(.system(.title, design: .serif))
        Text(
          "Illustration artistique générique, sans lien avec votre datation. Ce dessin ne représente ni une échographie ni une mesure de votre bébé."
        )
        .font(.callout)
        Image("Reverie").resizable().scaledToFit()
          .scaleEffect(CGFloat(scale))
          .clipShape(.rect(cornerRadius: 28))
          .accessibilityLabel(
            "Bébé recroquevillé, les mains près du visage, dans une bulle aux tons de pêche et de prune."
          )
        HStack {
          Image(systemName: "minus.magnifyingglass")
          Slider(value: $scale, in: 1...2.5).accessibilityLabel("Agrandissement")
          Image(systemName: "plus.magnifyingglass")
        }
      }.padding()
    }.navigationTitle("Rêverie").navigationBarTitleDisplayMode(.inline)
  }
}

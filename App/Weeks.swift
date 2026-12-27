import SwiftUI

struct Weeks: View {
  @State var age: Int
  var body: some View {
    let week = Week.all[age - 1]
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        Text("Semaine \(age)").heading().contentTransition(.numericText())
        ScrollViewReader { reader in
          ScrollView(.horizontal) {
            HStack {
              ForEach(1...42, id: \.self) { n in
                Button {
                  age = n
                  reader.scrollTo(n, anchor: .center)
                } label: {
                  VStack(spacing: 4) {
                    Text("\(n)").font(.title3.bold())
                    Text("SA").font(.caption2.weight(.medium))
                  }.frame(width: 52, height: 72).foregroundStyle(n == age ? Color.white : Color.ink)
                    .background(n == age ? Color.berry : Color.petal, in: Capsule())
                }.id(n).accessibilityLabel("\(n) semaines d’aménorrhée").accessibilityAddTraits(
                  n == age ? .isSelected : [])
              }
            }
          }.scrollIndicators(.hidden).onAppear { reader.scrollTo(age, anchor: .center) }
        }
        VStack(alignment: .leading, spacing: 16) {
          Landscape(name: "Lagon", height: 132)
          VStack(alignment: .leading, spacing: 12) {
            Text("Le développement").captionLine()
            if let size = week.size {
              Text("≈ \(size)").font(.system(.title2, design: .serif, weight: .semibold))
                .foregroundStyle(Color.ink)
              Text(age < 20 ? "Longueur indicative tête-fesses" : "Longueur indicative tête-talons")
                .font(.footnote).foregroundStyle(.secondary)
            }
            Text(week.description).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
            if let source = week.source {
              Link("Source · NHS (anglais)", destination: source).font(.footnote)
            }
          }.padding(.horizontal, 18).padding(.bottom, 20)
        }.clipShape(.rect(cornerRadius: 26)).sheetCard()
        NavigationLink {
          Checklist(kind: "Questions")
        } label: {
          StoryRow(
            symbol: "bubble.left", title: "Mes questions",
            detail: "Préparer la prochaine consultation")
        }.buttonStyle(.plain)
        Text(
          "Ces repères généraux ne sont pas les mesures de votre bébé. Si vous sentez moins de mouvements que d’habitude, appelez immédiatement la maternité."
        ).font(.footnote).foregroundStyle(.secondary)
      }.padding(20)
    }.sensoryFeedback(.selection, trigger: age).page().navigationTitle("Semaine par semaine")
      .navigationBarTitleDisplayMode(.inline)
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
    }.page().navigationTitle("Rêverie").navigationBarTitleDisplayMode(.inline)
  }
}

import SwiftUI

struct Welcome: View {
  @Environment(\.accessibilityReduceMotion) var reduceMotion
  @State private var animate = false

  var body: some View {
    NavigationStack {
      ScrollView {
        VStack(spacing: 24) {
          ZStack {
            ForEach(0..<3) { index in
              Circle().stroke(.pink.opacity(0.13), lineWidth: 1)
                .padding(CGFloat(index * 24))
            }
            Image("Mark").resizable().frame(width: 128, height: 128)
              .clipShape(.rect(cornerRadius: 38))
              .shadow(color: .purple.opacity(0.24), radius: 22, y: 12)
              .scaleEffect(animate ? 1.04 : 1)
          }.frame(width: 252, height: 252).accessibilityHidden(true)
          Text("Tiboutchou").font(.system(.largeTitle, design: .serif, weight: .bold))
            .accessibilityAddTraits(.isHeader)
          Text("Votre grossesse, au fil des jours").font(.title3.weight(.medium))
          Text(
            "Gardez vos souvenirs, vos questions et vos prochains rendez-vous dans un même carnet."
          )
          .foregroundStyle(.secondary)
        }.multilineTextAlignment(.center).padding(28)
      }
      .background(
        LinearGradient(
          colors: [.pink.opacity(0.13), .orange.opacity(0.04), .purple.opacity(0.1)],
          startPoint: .topLeading, endPoint: .bottomTrailing
        ).ignoresSafeArea()
      )
      .safeAreaInset(edge: .bottom) {
        VStack(spacing: 16) {
          Label("Sur cet iPhone, sans compte", systemImage: "lock").font(.footnote)
          NavigationLink {
            Setup()
          } label: {
            Text("Créer mon carnet").bold().frame(maxWidth: .infinity)
          }.accessibilityIdentifier("begin").buttonStyle(.borderedProminent).tint(
            Color(red: 0.53, green: 0.17, blue: 0.33)
          ).foregroundStyle(.white).controlSize(.large)
        }.padding(24)
      }
      .onAppear {
        if !reduceMotion {
          withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
            animate = true
          }
        }
      }
    }
  }
}

import SwiftUI

struct Welcome: View {
  @Environment(\.accessibilityReduceMotion) var reduce
  @State private var entered = false
  var body: some View {
    NavigationStack {
      GeometryReader { geo in
        ScrollView {
          VStack(spacing: 0) {
            Landscape(name: "Maman", height: min(geo.size.width * 1.48, geo.size.height * 0.68))
              .overlay(alignment: .bottom) {
                LinearGradient(
                  colors: [.paper.opacity(0), .paper], startPoint: .top, endPoint: .bottom
                ).frame(height: 100)
              }
            VStack(spacing: 15) {
              Text("Tiboutchou").font(.system(size: 48, weight: .semibold, design: .serif))
                .minimumScaleFactor(0.65).lineLimit(1).foregroundStyle(Color.ink)
              Text("Votre grossesse, au fil des jours").font(.body).foregroundStyle(.secondary)
              NavigationLink {
                Setup()
              } label: {
                HStack {
                  Text("Créer mon carnet")
                  Image(systemName: "arrow.right")
                }
              }.accessibilityIdentifier("begin").buttonStyle(PlumButton()).padding(.top, 13)
              Label("Sur cet iPhone, sans compte", systemImage: "lock").font(.footnote)
                .foregroundStyle(.secondary)
            }.padding(.horizontal, 30).padding(.bottom, 22).padding(.top, -28)
              .offset(y: entered || reduce ? 0 : 14)
          }.multilineTextAlignment(.center)
        }.scrollIndicators(.hidden)
      }.background(Color.paper).ignoresSafeArea(edges: .top)
        .onAppear { withAnimation(.easeOut(duration: 0.6)) { entered = true } }
    }
  }
}

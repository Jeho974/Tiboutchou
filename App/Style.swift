import SwiftUI

extension Color {
  static let paper = Color(
    uiColor: UIColor {
      $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.105, green: 0.064, blue: 0.098, alpha: 1)
        : UIColor(red: 1, green: 0.971, blue: 0.95, alpha: 1)
    })
  static let ink = Color(
    uiColor: UIColor {
      $0.userInterfaceStyle == .dark
        ? UIColor(red: 1, green: 0.92, blue: 0.89, alpha: 1)
        : UIColor(red: 0.23, green: 0.105, blue: 0.17, alpha: 1)
    })
  static let petal = Color(
    uiColor: UIColor {
      $0.userInterfaceStyle == .dark
        ? UIColor(red: 0.21, green: 0.132, blue: 0.18, alpha: 1) : .white
    })
  static let berry = Color(red: 0.53, green: 0.15, blue: 0.28)
}
extension View {
  func page() -> some View {
    self.scrollContentBackground(.hidden).background(Color.paper.ignoresSafeArea())
  }
  func sheetCard() -> some View {
    self.background(Color.petal, in: .rect(cornerRadius: 26))
      .shadow(color: .berry.opacity(0.08), radius: 14, y: 6)
  }
  func captionLine() -> some View {
    self.font(.caption.weight(.bold)).tracking(1.6).textCase(.uppercase).foregroundStyle(
      Color.accentColor)
  }
  func heading() -> some View {
    self.font(.system(.title, design: .serif, weight: .semibold)).foregroundStyle(Color.ink)
  }
}
struct PlumButton: ButtonStyle {
  @Environment(\.accessibilityReduceMotion) var reduce
  func makeBody(configuration: Configuration) -> some View {
    configuration.label.font(.headline).frame(maxWidth: .infinity).padding(.vertical, 17)
      .foregroundStyle(.white).background(
        LinearGradient(
          colors: [.berry, Color(red: 0.37, green: 0.12, blue: 0.26)], startPoint: .leading,
          endPoint: .trailing), in: Capsule()
      )
      .shadow(color: .berry.opacity(0.22), radius: 10, y: 6)
      .scaleEffect(configuration.isPressed && !reduce ? 0.97 : 1)
      .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
  }
}
struct Medallion: View {
  let symbol: String
  var tone: Color = .accentColor
  var body: some View {
    Image(systemName: symbol).font(.title3.weight(.medium)).frame(width: 46, height: 46)
      .foregroundStyle(tone).background(tone.opacity(0.13), in: Circle()).accessibilityHidden(true)
  }
}
struct StoryRow: View {
  let symbol: String
  let title: String
  let detail: String
  var body: some View {
    HStack(spacing: 14) {
      Medallion(symbol: symbol)
      VStack(alignment: .leading, spacing: 4) {
        Text(title).font(.headline).foregroundStyle(Color.ink)
        Text(detail).font(.subheadline).foregroundStyle(.secondary)
      }.frame(maxWidth: .infinity, alignment: .leading)
      Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.secondary)
    }.padding(16).sheetCard().contentShape(Rectangle())
  }
}
struct Landscape: View {
  let name: String
  let height: CGFloat
  var body: some View {
    Color.clear.frame(height: height).overlay { Image(name).resizable().scaledToFill() }.clipped()
      .accessibilityHidden(true)
  }
}

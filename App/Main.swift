import LocalAuthentication
import SwiftData
import SwiftUI
import UserNotifications

@Model final class Profile {
  var mother = ""
  var partner = ""
  var baby = ""
  var sex = "Inconnu"
  var multiple = false
  var method = Method.period.rawValue
  var date = Date()
  var age = 0
  var zone = TimeZone.current.identifier
  var locked = false
  init() {}
  func copyFields(from other: Profile) {
    mother = other.mother
    partner = other.partner
    baby = other.baby
    sex = other.sex
    multiple = other.multiple
    method = other.method
    date = other.date
    age = other.age
    zone = other.zone
  }
  func status(_ now: Date) -> Dating {
    Dating(
      Method(rawValue: method) ?? .period, date: date, age: age, today: now,
      zone: TimeZone(identifier: zone) ?? .current)
  }
}

@Model final class Entry {
  var key = UUID()
  var kind: String
  var title: String
  var date: Date
  var value: Double?
  var done = false
  @Attribute(.externalStorage) var photo: Data?
  init(_ kind: String, _ title: String, date: Date = .now, value: Double? = nil) {
    self.kind = kind
    self.title = title
    self.date = date
    self.value = value
  }
}

@main struct TiboutchouApp: App {
  var body: some Scene {
    WindowGroup {
      Root().environment(\.locale, Locale(identifier: "fr_FR"))
        .tint(
          Color(
            uiColor: UIColor {
              $0.userInterfaceStyle == .dark
                ? UIColor(red: 1, green: 0.69, blue: 0.78, alpha: 1)
                : UIColor(red: 0.55, green: 0.17, blue: 0.34, alpha: 1)
            }))
    }.modelContainer(
      for: [Profile.self, Entry.self],
      inMemory: ProcessInfo.processInfo.arguments.contains("-Fixture"))
  }
}

struct Root: View {
  @Query var profiles: [Profile]
  @Environment(\.scenePhase) var phase
  @State private var unlocked = false
  @State private var failure = false
  var body: some View {
    Group {
      if let p = profiles.first {
        if p.locked && !unlocked {
          Button("Déverrouiller le carnet") {
            Task {
              unlocked =
                (try? await LAContext().evaluatePolicy(
                  .deviceOwnerAuthentication, localizedReason: "Accéder à Tiboutchou")) == true
              failure = !unlocked
            }
          }
          if failure { Text("Accès refusé. Réessayez.") }
        } else {
          TabView {
            NavigationStack { Home(p: p) }.tabItem { Label("Accueil", systemImage: "heart") }
            NavigationStack { Notebook(calendar: true) }.tabItem {
              Label("Agenda", systemImage: "calendar")
            }
            NavigationStack { Notebook(calendar: false) }.tabItem {
              Label("Journal", systemImage: "book")
            }
            NavigationStack { Tools(p: p) }.tabItem {
              Label("Outils", systemImage: "square.grid.2x2")
            }
          }
        }
      } else {
        Welcome()
      }
    }
    .privacySensitive()
    .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    .onChange(of: phase) { if phase == .background { unlocked = false } }
  }
}

struct Setup: View {
  let original: Profile?
  @State private var p: Profile
  init(p: Profile? = nil) {
    original = p
    let draft = Profile()
    if ProcessInfo.processInfo.arguments.contains("-Fixture") {
      draft.date = Calendar.current.date(byAdding: .day, value: -140, to: .now) ?? .now
    }
    if let p { draft.copyFields(from: p) }
    _p = State(initialValue: draft)
  }
  @Environment(\.modelContext) var context
  @Environment(\.dismiss) var dismiss
  @State var failed = false
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) {
        Text("Faisons connaissance").heading()
        Text("Votre famille · facultatif").captionLine()
        VStack(spacing: 16) {
          HStack {
            Medallion(symbol: "person")
            TextField("Votre prénom", text: $p.mother)
          }
          Divider()
          HStack {
            Medallion(symbol: "person.2")
            TextField("Deuxième parent", text: $p.partner)
          }
          Divider()
          HStack {
            Medallion(symbol: "heart")
            TextField("Bébé", text: $p.baby)
          }
          Picker("Sexe", selection: $p.sex) {
            ForEach(["Inconnu", "Fille", "Garçon"], id: \.self) { Text($0) }
          }
          .pickerStyle(.segmented)
          Toggle("Grossesse multiple", isOn: $p.multiple)
        }.padding(18).sheetCard()
        Text("Votre grossesse").captionLine()
        VStack(alignment: .leading, spacing: 12) {
          HStack {
            Text("Datation")
            Spacer()
            Picker("Repère", selection: $p.method) {
              ForEach(Method.allCases, id: \.rawValue) { Text($0.rawValue) }
            }.onChange(of: p.method) { p.age = 0 }
          }
          Divider()
          DatePicker(p.method, selection: $p.date, displayedComponents: .date)
            .environment(\.timeZone, TimeZone(identifier: p.zone) ?? .current)
          if p.method == Method.scan.rawValue {
            Stepper(
              "\(p.age/7) SA",
              value: Binding(get: { p.age / 7 }, set: { p.age = $0 * 7 + p.age % 7 }), in: 0...42)
            Stepper(
              "\(p.age%7) jours",
              value: Binding(get: { p.age % 7 }, set: { p.age = (p.age / 7) * 7 + $0 }), in: 0...6)
          }
          if p.method == Method.transfer.rawValue {
            Stepper("Embryon à J\(p.age)", value: $p.age, in: 0...7)
          }
        }.padding(18).sheetCard()
        Text(
          "Estimation à 41 SA. Privilégiez la date de terme donnée par votre équipe, notamment en cas de grossesse multiple."
        )
        .font(.footnote).foregroundStyle(.secondary)
        if !(0...308).contains(p.status(.now).days)
          || (p.date > Date() && p.method != Method.term.rawValue)
        {
          Text("Vérifiez votre date de référence.").foregroundStyle(.red)
        } else {
          Button("Enregistrer") {
            if let original { original.copyFields(from: p) } else { context.insert(p) }
            do {
              try context.save()
              dismiss()
            } catch {
              context.rollback()
              failed = true
            }
          }.buttonStyle(PlumButton()).accessibilityIdentifier("save")
        }
        if failed { Text("Enregistrement impossible.") }
      }.padding(20)
    }.page().scrollDismissesKeyboard(.interactively).navigationTitle("Tiboutchou")
      .navigationBarTitleDisplayMode(.inline)
  }
}

struct Home: View {
  let p: Profile
  @Query(sort: \Entry.date) var entries: [Entry]
  @State var writing = false
  @State var planning = false
  var body: some View {
    TimelineView(.everyMinute) { tick in
      let x = p.status(tick.date)
      let week = Week.all.first(where: { $0.age == x.weeks })
      let size = week?.size
      ScrollView {
        VStack(alignment: .leading, spacing: 18) {
          HStack {
            VStack(alignment: .leading, spacing: 4) {
              Text(tick.date, format: .dateTime.weekday(.wide).day().month(.wide)).captionLine()
              Text(p.mother.isEmpty ? "Aujourd’hui" : "Bonjour \(p.mother)").heading()
            }
            Spacer()
            NavigationLink {
              Setup(p: p)
            } label: {
              Medallion(symbol: "person.crop.circle")
            }.accessibilityLabel("Mon profil")
          }
          hero(x)
          Text("Cette semaine").heading().padding(.top, 4)
          NavigationLink {
            Weeks(age: min(42, max(1, x.weeks)))
          } label: {
            StoryRow(
              symbol: "leaf.fill", title: size.map { "Environ \($0)" } ?? "Le guide de grossesse",
              detail: "Découvrir les étapes du développement")
          }.accessibilityIdentifier("weeks")
          NavigationLink {
            Reverie()
          } label: {
            HStack(spacing: 16) {
              Image("Reverie").resizable().scaledToFill().frame(width: 82, height: 88).clipShape(
                .rect(cornerRadius: 19))
              VStack(alignment: .leading, spacing: 4) {
                Text("Rêverie").font(.system(.title3, design: .serif, weight: .semibold))
                  .foregroundStyle(Color.ink)
                Text("La fin de grossesse en illustration").font(.subheadline).foregroundStyle(
                  .secondary)
              }.frame(maxWidth: .infinity, alignment: .leading)
              Image(systemName: "arrow.up.right").padding(.trailing, 10)
            }.padding(9).sheetCard()
          }.accessibilityIdentifier("art")
          Text("Mon carnet").heading()
          Button {
            writing = true
          } label: {
            StoryRow(
              symbol: "pencil.line", title: "Écrire un souvenir",
              detail: "Une photo, un mot, une émotion")
          }
          let next = entries.first(where: { $0.kind == "Agenda" && $0.date >= tick.date })
          Button {
            planning = true
          } label: {
            StoryRow(
              symbol: "calendar.badge.plus", title: next?.title ?? "Ajouter un rendez-vous",
              detail: next?.date.formatted() ?? "Choisir une date et un rappel")
          }
          NavigationLink {
            Guide()
          } label: {
            StoryRow(
              symbol: "stethoscope", title: "Mon suivi prénatal", detail: "Examens et consultations"
            )
          }
          Text("Repères indicatifs. En cas de doute, contactez votre maternité.").font(.footnote)
            .foregroundStyle(.secondary)
        }.buttonStyle(.plain).padding(20)
      }.page().scrollIndicators(.hidden)
    }.navigationTitle("Aujourd’hui").toolbar(.hidden, for: .navigationBar)
      .sheet(isPresented: $writing) { Editor(calendar: false, date: .now) }
      .sheet(isPresented: $planning) { Editor(calendar: true, date: .now) }
  }
  func hero(_ x: Dating) -> some View {
    VStack(spacing: 0) {
      VStack(alignment: .leading, spacing: 8) {
        Text(p.baby.isEmpty ? (p.multiple ? "Mes bébés" : "Mon bébé") : p.baby)
          .font(.subheadline.bold()).padding(.horizontal, 13).padding(.vertical, 7).background(
            .black.opacity(0.39), in: Capsule())
        Spacer(minLength: 56)
        Text("\(x.weeks) SA + \(x.days%7) j").font(
          .system(.largeTitle, design: .serif, weight: .bold))
        if x.month > 0 {
          Text("\(max(0,x.weeks-2)) SG    ·    Mois \(x.month)    ·    Trimestre \(x.trimester)")
            .font(.subheadline.weight(.medium))
        } else {
          Text("Avant la conception estimée")
        }
      }.foregroundStyle(.white).padding(20).frame(
        maxWidth: .infinity, minHeight: 205, alignment: .leading
      )
      .background {
        GeometryReader { g in
          Image("Lagon").resizable().scaledToFill().frame(
            width: g.size.width, height: g.size.height
          ).clipped()
            .overlay(
              LinearGradient(
                colors: [
                  .clear, .black.opacity(0.06),
                  Color(red: 0.19, green: 0.04, blue: 0.14).opacity(0.92),
                ], startPoint: .top, endPoint: .bottom))
        }
      }
      VStack(alignment: .leading, spacing: 10) {
        HStack {
          Text(
            x.remaining >= 0 ? "Encore \(x.remaining) jours" : "Terme dépassé de \(-x.remaining) j"
          ).font(.headline)
          Spacer()
          Text(x.progress, format: .percent.precision(.fractionLength(0))).font(.headline)
            .foregroundStyle(Color.accentColor)
        }
        GeometryReader { g in
          Capsule().fill(Color.accentColor.opacity(0.12)).overlay(alignment: .leading) {
            Capsule().fill(
              LinearGradient(
                colors: [.orange, .pink, .berry], startPoint: .leading, endPoint: .trailing)
            )
            .frame(width: g.size.width * CGFloat(x.progress))
          }
        }.frame(height: 7)
        HStack {
          Text("Terme estimé")
          Spacer()
          Text(x.due, style: .date).environment(
            \.timeZone, TimeZone(identifier: p.zone) ?? .current)
        }.font(.subheadline).foregroundStyle(.secondary)
      }.padding(20)
    }.foregroundStyle(Color.ink).clipShape(.rect(cornerRadius: 26)).sheetCard()
  }
}

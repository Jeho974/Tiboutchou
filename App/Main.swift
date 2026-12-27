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
    Form {
      Section("Votre famille · facultatif") {
        TextField("Votre prénom", text: $p.mother)
        TextField("Deuxième parent", text: $p.partner)
        TextField("Bébé", text: $p.baby)
        Picker("Sexe", selection: $p.sex) {
          ForEach(["Inconnu", "Fille", "Garçon"], id: \.self) { Text($0) }
        }
        Toggle("Grossesse multiple", isOn: $p.multiple)
      }
      Section {
        Picker("Repère", selection: $p.method) {
          ForEach(Method.allCases, id: \.rawValue) { Text($0.rawValue) }
        }.onChange(of: p.method) { p.age = 0 }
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
      } footer: {
        Text(
          "Estimation à 41 SA. Privilégiez la date de terme donnée par votre équipe, notamment en cas de grossesse multiple."
        )
      }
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
        }.accessibilityIdentifier("save")
      }
      if failed { Text("Enregistrement impossible.") }
    }.navigationTitle("Tiboutchou")
  }
}

struct Home: View {
  let p: Profile
  @Query(sort: \Entry.date) var entries: [Entry]
  var body: some View {
    TimelineView(.everyMinute) { tick in
      let x = p.status(tick.date)
      ScrollView {
        VStack(alignment: .leading, spacing: 22) {
          VStack(spacing: 14) {
            Text(p.baby.isEmpty ? (p.multiple ? "Mes bébés" : "Mon bébé") : p.baby)
              .font(.system(.title, design: .serif))
            ZStack {
              Circle().stroke(.white.opacity(0.35), lineWidth: 9)
              Circle().trim(from: 0, to: CGFloat(x.progress))
                .stroke(.white, style: StrokeStyle(lineWidth: 9, lineCap: .round)).rotationEffect(
                  .degrees(-90))
              VStack {
                Image(systemName: "heart.fill").font(.title)
                Text("\(x.weeks) SA + \(x.days%7) j").font(.title2.bold())
                Text(x.progress.formatted(.percent.precision(.fractionLength(0))))
              }
            }.frame(minHeight: 195).aspectRatio(1, contentMode: .fit).padding(.horizontal, 32)
            Text("Trimestre \(x.trimester)")
            if x.month > 0 {
              Text("\(max(0,x.weeks-2)) SG · Mois \(x.month)")
            } else {
              Text("Avant la conception estimée")
            }
            Text(
              x.remaining >= 0
                ? "Encore \(x.remaining) jours" : "Terme estimé dépassé de \(-x.remaining) j"
            ).bold()
            Text(x.due, style: .date)
              .environment(\.timeZone, TimeZone(identifier: p.zone) ?? .current)
          }.frame(maxWidth: .infinity).padding(24).foregroundStyle(.white)
            .background(
              LinearGradient(
                colors: [
                  Color(red: 0.56, green: 0.25, blue: 0.38),
                  Color(red: 0.31, green: 0.23, blue: 0.43),
                ], startPoint: .topLeading, endPoint: .bottomTrailing),
              in: RoundedRectangle(cornerRadius: 36))
          NavigationLink {
            Weeks(age: min(42, max(1, x.weeks)))
          } label: {
            VStack(alignment: .leading) {
              Label("Semaine par semaine", systemImage: "leaf").bold()
              if let size = Week.all.first(where: { $0.age == x.weeks })?.size {
                Text("Repère général ≈ \(size)")
              }
            }
          }.accessibilityIdentifier("weeks")
          NavigationLink("En images · La fin de grossesse") { Reverie() }.accessibilityIdentifier(
            "art")
          Text("À venir").font(.title2.bold())
          if let e = entries.first(where: { $0.kind == "Agenda" && $0.date >= tick.date }) {
            Text(e.title).bold()
            Text(e.date.formatted())
          } else {
            Text("Aucun rendez-vous prévu").foregroundStyle(.secondary)
          }
          NavigationLink("Mon suivi prénatal") { Guide() }
          Text("Repères indicatifs. En cas de doute, contactez votre maternité.").font(.footnote)
        }.padding()
      }
    }.navigationTitle(p.mother.isEmpty ? "Aujourd’hui" : "Bonjour \(p.mother)")
      .toolbar { NavigationLink("Profil") { Setup(p: p) } }
  }
}

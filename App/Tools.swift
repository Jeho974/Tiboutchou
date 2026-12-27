import LocalAuthentication
import SwiftData
import SwiftUI
import UserNotifications

struct Tools: View {
  @Bindable var p: Profile
  @Query(sort: \Entry.date, order: .reverse) var all: [Entry]
  @Environment(\.modelContext) var context
  @State var confirm = false
  @State var error = ""
  var body: some View {
    List {
      Section {
        VStack(alignment: .leading, spacing: 18) {
          Text("Mes essentiels").heading()
          LazyVGrid(columns: [GridItem(.adaptive(minimum: 143), spacing: 12)], spacing: 12) {
            NavigationLink {
              Counter(contractions: false)
            } label: {
              Tile(title: "Mouvements", symbol: "figure.child", tone: .pink)
            }
            NavigationLink {
              Counter(contractions: true)
            } label: {
              Tile(title: "Contractions", symbol: "timer", tone: .purple)
            }
            NavigationLink {
              Guide()
            } label: {
              Tile(title: "Suivi prénatal", symbol: "stethoscope", tone: .teal)
            }
            NavigationLink {
              Nutrition()
            } label: {
              Tile(title: "Alimentation", symbol: "leaf.fill", tone: .green)
            }
          }.buttonStyle(.plain)
          VStack(alignment: .leading, spacing: 12) {
            Text(
              "Si vous êtes inquiète, contactez la maternité sans attendre la fin d’un comptage."
            ).font(.subheadline)
            HStack {
              Link("SAMU · 15", destination: URL(string: "tel:15")!)
              Spacer()
              Link("Urgences · 112", destination: URL(string: "tel:112")!)
            }.font(.subheadline.bold()).buttonStyle(.borderless)
          }.padding(16).sheetCard()
        }.padding(.vertical, 6)
      }.listRowBackground(Color.clear).listRowInsets(EdgeInsets())
      Section {
        NavigationLink {
          LeaveView(p: p, count: p.multiple ? 2 : 1)
        } label: {
          Label("Congés du secteur privé", systemImage: "calendar")
        }
        NavigationLink(p.partner.isEmpty ? "Deuxième parent" : p.partner) {
          List {
            Text(
              "Prenez un moment pour demander quel soutien serait utile cette semaine. Proposez de noter ensemble les questions pour le prochain rendez-vous."
            )
            NavigationLink("Nos rendez-vous") { Notebook(calendar: true) }
            ForEach(["Questions", "Projet de naissance", "Retour à la maison"], id: \.self) {
              name in
              NavigationLink(name) { Checklist(kind: name) }
            }
          }.navigationTitle("À deux")
        }
      }.listRowBackground(Color.petal)
      Section("Préparer son arrivée") {
        ForEach(
          [
            "Valise", "Achats", "Chambre", "Démarches", "Prénoms", "Questions",
            "Projet de naissance", "Retour à la maison",
          ], id: \.self
        ) { name in
          NavigationLink(name) { Checklist(kind: name) }
        }
      }
      Section("Confidentialité") {
        Button(p.locked ? "Désactiver le verrouillage" : "Activer Face ID ou le code") {
          Task {
            if (try? await LAContext().evaluatePolicy(
              .deviceOwnerAuthentication, localizedReason: "Modifier la protection du carnet"))
              == true
            {
              p.locked.toggle()
            } else {
              error = "Authentification impossible."
            }
          }
        }
        ShareLink(
          item: all.map {
            "\($0.date.formatted()) · \($0.kind) · \($0.title) · \($0.value?.description ?? "")"
          }.joined(separator: "\n")
        ) {
          Text("Partager les entrées en texte, sans photos")
        }
        Text("Le destinataire pourra conserver les données partagées.").font(.footnote)
        Button("Effacer le carnet", role: .destructive) { confirm = true }
        if !error.isEmpty { Text(error) }
      }
    }.page().listSectionSpacing(20).navigationTitle("Outils").navigationBarTitleDisplayMode(.inline)
      .confirmationDialog(
        "Effacer le profil, les entrées et les photos du carnet ?", isPresented: $confirm
      ) {
        Button("Tout effacer", role: .destructive) {
          do {
            for row in all { context.delete(row) }
            context.delete(p)
            try context.save()
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
            UNUserNotificationCenter.current().removeAllDeliveredNotifications()
          } catch {
            context.rollback()
            self.error = "Suppression impossible."
          }
        }
      }
  }
}

struct Checklist: View {
  let kind: String
  @Query(sort: \Entry.date) var all: [Entry]
  @Environment(\.modelContext) var context
  @State var text = ""
  var body: some View {
    List {
      TextField("Nouvel élément", text: $text, axis: .vertical)
      Button("Ajouter") {
        context.insert(Entry(kind, text))
        text = ""
      }
      .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
      ForEach(all.filter { $0.kind == kind }) { item in
        Button {
          item.done.toggle()
        } label: {
          Label(
            item.title,
            systemImage: kind == "Prénoms"
              ? (item.done ? "star.fill" : "star")
              : (item.done ? "checkmark.circle.fill" : "circle"))
        }.accessibilityValue(item.done ? "Sélectionné" : "Non sélectionné")
          .swipeActions { Button("Supprimer", role: .destructive) { context.delete(item) } }
      }
    }.page().navigationTitle(kind)
  }
}

struct Counter: View {
  let contractions: Bool
  @Environment(\.modelContext) var context
  @Query(sort: \Entry.date, order: .reverse) var all: [Entry]
  var kind: String { contractions ? "Contractions" : "Mouvements" }
  var rows: [Entry] { all.filter { $0.kind == kind } }
  var body: some View {
    List {
      Text(
        "Si bébé bouge moins que d’habitude ou en cas de doute, contactez immédiatement la maternité. N’attendez pas un nombre précis."
      )
      if contractions, let running = rows.first, running.value == nil {
        Text(running.date, style: .timer).font(.largeTitle.monospacedDigit())
        Button("Arrêter") { running.value = max(0, -running.date.timeIntervalSinceNow) }
      } else {
        if !contractions {
          Text("Aujourd’hui · \(rows.filter { Calendar.current.isDateInToday($0.date) }.count)")
            .font(.title2)
        }
        Button(contractions ? "Démarrer" : "Un mouvement") { context.insert(Entry(kind, kind)) }
      }
      Section("Historique") {
        let history = rows
        ForEach(Array(history.enumerated()), id: \.element.key) { i, item in
          VStack(alignment: .leading) {
            Text(item.date.formatted())
            if let duration = item.value { Text("Durée · \(Int(duration)) s") }
            if contractions && i + 1 < history.count {
              Text("Entre débuts · \(Int(item.date.timeIntervalSince(history[i+1].date))) s")
            }
          }.swipeActions { Button("Supprimer", role: .destructive) { context.delete(item) } }
        }
      }
    }.page().navigationTitle(kind).sensoryFeedback(.impact, trigger: rows.count)
  }
}

struct Guide: View {
  var body: some View {
    List {
      Section("Sept visites prénatales") {
        Text(
          "Avant la fin du troisième mois, prévoyez le premier examen et vérifiez la déclaration de grossesse avec votre professionnel. Confirmez sa réception auprès de la CAF et de votre caisse d’assurance maladie."
        )
        Text(
          "Du quatrième au neuvième mois, une visite par mois est prévue. Au cinquième mois, le suivi comprend notamment une prise de sang et une échographie qui examine la morphologie et la croissance."
        )
        Link(
          "Service Public · examens",
          destination: URL(string: "https://www.service-public.fr/particuliers/vosdroits/F963")!)
      }
      Section("Suivi en France") {
        Text(
          "Après la première consultation, prévoyez un rendez-vous par mois. Demandez à votre médecin ou sage-femme quand réaliser les échographies et les analyses biologiques."
        )
        Text(
          "L’entretien prénatal précoce est obligatoire. Pensez à le programmer dès le début. Vous pouvez y aller seule ou en couple pour parler de vos besoins et de la préparation à la naissance."
        )
        NavigationLink("Préparer mes questions") { Checklist(kind: "Questions") }
        Link(
          "Source · Assurance Maladie",
          destination: URL(
            string:
              "https://www.ameli.fr/assure/sante/devenir-parent/grossesse/grossesse-en-bonne-sante/grossesse/consultation-suivi-mensuel"
          )!)
      }
    }.navigationTitle("Suivi prénatal")
  }
}

private struct Tile: View {
  let title: String
  let symbol: String
  let tone: Color
  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      HStack {
        Image(systemName: symbol).font(.title2).foregroundStyle(Color.ink)
        Spacer()
        Image(systemName: "arrow.up.right").font(.footnote.weight(.semibold)).foregroundStyle(
          .secondary)
      }
      Text(title).font(.headline).foregroundStyle(Color.ink)
    }.padding(16).background(
      LinearGradient(
        colors: [tone.opacity(0.17), tone.opacity(0.035)], startPoint: .topLeading,
        endPoint: .bottomTrailing), in: .rect(cornerRadius: 23)
    ).sheetCard()
  }
}

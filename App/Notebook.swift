import Charts
import PhotosUI
import SwiftData
import SwiftUI
import UniformTypeIdentifiers
import UserNotifications

struct Notebook: View {
  let calendar: Bool
  @Query(sort: \Entry.date, order: .reverse) var all: [Entry]
  @Environment(\.modelContext) var context
  @State var date = Date()
  @State var query = ""
  @State var adding = false
  @State var selected: Date?
  @State var period = 0
  @State private var document: Album?
  @State private var exporting = false
  @State private var exportFailed = false
  @State private var photosOnly = false
  var items: [Entry] {
    all.filter {
      $0.kind == (calendar ? "Agenda" : "Journal")
        && (!photosOnly || $0.photo != nil)
        && (query.isEmpty || $0.title.localizedCaseInsensitiveContains(query))
        && (!calendar || period == 2
          || Calendar.current.isDate(
            $0.date, equalTo: date, toGranularity: period == 0 ? .day : .weekOfYear))
    }
  }
  var body: some View {
    List {
      if calendar {
        DatePicker("Jour", selection: $date, displayedComponents: .date).datePickerStyle(.graphical)
        Picker("Période", selection: $period) {
          Text("Jour").tag(0)
          Text("Semaine").tag(1)
          Text("Tout").tag(2)
        }.pickerStyle(.segmented)
      } else {
        Section {
          Toggle("Photos uniquement", isOn: $photosOnly)
          if !items.isEmpty {
            Button("Exporter la sélection en PDF") {
              document = Album(entries: items)
              exporting = true
            }
          }
        } footer: {
          Text(
            "Le PDF inclut les photos, les notes et les mesures visibles. Choisissez un emplacement privé."
          )
        }
        let weights = items.filter { $0.value != nil }
        if !weights.isEmpty {
          Section("Poids · kg") {
            Chart(weights.reversed()) { row in
              LineMark(x: .value("Date", row.date), y: .value("kg", row.value ?? 0))
                .symbol(.circle)
            }.frame(height: 160).chartXSelection(value: $selected)
            if let selected,
              let nearest = weights.min(by: {
                abs($0.date.timeIntervalSince(selected)) < abs($1.date.timeIntervalSince(selected))
              })
            {
              Text("\(nearest.date.formatted()) · \((nearest.value ?? 0).formatted()) kg")
            }
          }
        }
      }
      if items.isEmpty {
        if query.isEmpty {
          ContentUnavailableView {
            Label(
              calendar ? "Du temps libre" : "Votre première page",
              systemImage: calendar ? "calendar" : "book.pages")
          } description: {
            Text(
              calendar
                ? "Aucun rendez-vous sur cette période."
                : "Une pensée, une photo ou une mesure pour garder une trace de cette journée.")
          } actions: {
            Button(calendar ? "Prévoir un rendez-vous" : "Écrire dans le journal") {
              adding = true
            }.buttonStyle(.borderedProminent).tint(Color(red: 0.53, green: 0.17, blue: 0.33))
              .foregroundStyle(.white)
          }
        } else {
          ContentUnavailableView.search(text: query)
        }
      }
      ForEach(items) { e in
        VStack(alignment: .leading, spacing: 8) {
          Text(e.date.formatted()).font(.caption).foregroundStyle(.secondary)
          Text(e.title)
          if let kg = e.value { Text("\(kg.formatted()) kg").bold() }
          if let data = e.photo, let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFit().clipShape(.rect(cornerRadius: 16))
              .accessibilityLabel("Souvenir")
          }
        }.swipeActions {
          Button("Supprimer", role: .destructive) {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [
              e.key.uuidString
            ])
            context.delete(e)
          }
        }
      }
    }.navigationTitle(calendar ? "Agenda" : "Journal")
      .fileExporter(
        isPresented: $exporting, document: document, contentType: .pdf,
        defaultFilename: "Mes souvenirs"
      ) { result in
        if case .failure = result { exportFailed = true }
        document = nil
      }
      .alert("Échec de l’export", isPresented: $exportFailed) { Button("Fermer", role: .cancel) {} }
      .searchable(text: $query, prompt: "Rechercher")
      .toolbar { Button("Ajouter", systemImage: "plus") { adding = true } }
      .sheet(isPresented: $adding) { Editor(calendar: calendar, date: calendar ? date : .now) }
  }
}

struct Editor: View {
  let calendar: Bool
  @State var date: Date
  @State var note = ""
  @State var weight = ""
  @State var photo: PhotosPickerItem?
  @State var reminder = false
  @State var error = ""
  @State var busy = false
  @Environment(\.dismiss) var dismiss
  @Environment(\.modelContext) var context
  var body: some View {
    NavigationStack {
      Form {
        DatePicker("Date", selection: $date)
        TextField(
          calendar ? "Rendez-vous et notes" : "Humeur, symptômes, sommeil…", text: $note,
          axis: .vertical)
        if calendar {
          Toggle("Rappel 30 minutes avant", isOn: $reminder)
        } else {
          Menu("Ajouter un ressenti") {
            ForEach(
              ["Joie", "Inquiétude", "Fatigue", "Énergie", "Nausées", "Douleur", "Sommeil agité"],
              id: \.self
            ) { tag in
              Button(tag) { note += (note.isEmpty ? "" : " · ") + tag }
            }
          }
          TextField("Poids en kg", text: $weight).keyboardType(.decimalPad)
          PhotosPicker(
            photo == nil ? "Joindre une photo" : "Changer la photo", selection: $photo,
            matching: .images)
        }
        if !error.isEmpty { Text(error).foregroundStyle(.red) }
        Button("Enregistrer") {
          busy = true
          Task { await save() }
        }.disabled(busy)
      }.navigationTitle(calendar ? "Rendez-vous" : "Mon souvenir")
    }
  }
  @MainActor func save() async {
    defer { busy = false }
    let kg = Double(weight.replacingOccurrences(of: ",", with: "."))
    if !weight.isEmpty && (kg == nil || !(kg ?? 0).isFinite || (kg ?? 0) <= 0) {
      error = "Poids invalide"
      return
    }
    if note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && photo == nil && kg == nil {
      error = "Ajoutez une information."
      return
    }
    let e = Entry(calendar ? "Agenda" : "Journal", note, date: date, value: kg)
    let center = UNUserNotificationCenter.current()
    do {
      if let photo {
        guard let data = try await photo.loadTransferable(type: Data.self),
          let image = UIImage(data: data), let jpeg = image.jpegData(compressionQuality: 0.85)
        else {
          error = "Photo illisible."
          return
        }
        e.photo = jpeg
      }
      if reminder {
        let when = date.addingTimeInterval(-1800)
        guard when > Date() else {
          error = "Le rappel doit être dans le futur."
          return
        }
        guard try await center.requestAuthorization(options: [.alert, .sound]) else {
          error = "Notifications refusées. Désactivez le rappel ou modifiez vos réglages."
          return
        }
        let content = UNMutableNotificationContent()
        content.title = "Rendez-vous dans 30 minutes"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(
          timeInterval: max(1, when.timeIntervalSinceNow), repeats: false)
        try await center.add(
          UNNotificationRequest(identifier: e.key.uuidString, content: content, trigger: trigger))
      }
      context.insert(e)
      try context.save()
      dismiss()
    } catch {
      context.rollback()
      center.removePendingNotificationRequests(withIdentifiers: [e.key.uuidString])
      self.error = "Enregistrement impossible. Réessayez."
    }
  }
}

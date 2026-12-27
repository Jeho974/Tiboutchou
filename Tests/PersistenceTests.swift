#if os(iOS)
  import SwiftData
  import XCTest
  @testable import Tiboutchou

  final class PersistenceTests: XCTestCase {
    @MainActor func testSaveReadErase() throws {
      let config = ModelConfiguration(isStoredInMemoryOnly: true)
      let store = try ModelContainer(for: Profile.self, Entry.self, configurations: config)
      let context = ModelContext(store)
      context.insert(Profile())
      for kind in ["Journal", "Agenda", "Mouvements", "Contractions"] {
        context.insert(Entry(kind, "Essai", value: 42))
      }
      try context.save()
      let next = ModelContext(store)
      let entries = try next.fetch(FetchDescriptor<Entry>())
      XCTAssertEqual(entries.count, 4)
      XCTAssertTrue(entries.allSatisfy { $0.value == 42 })
      for item in entries { next.delete(item) }
      for item in try next.fetch(FetchDescriptor<Profile>()) { next.delete(item) }
      try next.save()
      let check = ModelContext(store)
      XCTAssertEqual(try check.fetchCount(FetchDescriptor<Entry>()), 0)
      XCTAssertEqual(try check.fetchCount(FetchDescriptor<Profile>()), 0)
    }
  }
#endif

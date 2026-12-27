#if os(iOS)
  import SwiftData
  import PDFKit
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

#if os(iOS)
  extension PersistenceTests {
    @MainActor func testAlbumPagination() throws {
      let entry = Entry(
        "Journal", String(repeating: "Un souvenir fictif. ", count: 500) + "Dernière page")
      let result = try XCTUnwrap(PDFDocument(data: Album(entries: [entry]).bytes))
      XCTAssertGreaterThan(result.pageCount, 1)
      XCTAssertTrue(result.string?.contains("Dernière page") == true)
    }
  }
#endif

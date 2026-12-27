import XCTest

@testable import Tiboutchou

final class DatingTests: XCTestCase {
  let zone = TimeZone(identifier: "Europe/Paris")!
  func day(_ s: String) -> Date { ISO8601DateFormatter().date(from: s + "T12:00:00Z")! }
  func testMethods() {
    for (m, d, a) in [
      (Method.period, "2024-02-28", 0), (.conception, "2024-03-13", 0),
      (.transfer, "2024-03-18", 5), (.scan, "2024-03-27", 28), (.term, "2024-12-11", 0),
    ] {
      let result = Dating(m, date: day(d), age: a, today: day("2024-04-03"), zone: zone)
      XCTAssertEqual(result.days, 35)
      XCTAssertEqual(result.remaining, 252)
    }
  }
  func testZones() {
    let instant = ISO8601DateFormatter().date(from: "2024-02-28T21:00:00Z")!
    XCTAssertEqual(Dating(.period, date: day("2024-02-28"), today: instant, zone: zone).days, 0)
    XCTAssertEqual(
      Dating(
        .period, date: day("2024-02-28"), today: instant,
        zone: TimeZone(identifier: "Indian/Reunion")!
      ).days, 1)
  }
  func testBounds() {
    for age in 0...305 {
      let x = Dating(.scan, date: day("2024-10-28"), age: age, today: day("2024-10-28"), zone: zone)
      XCTAssertEqual(x.days, age)
      XCTAssertEqual(x.trimester, age < 98 ? 1 : age < 196 ? 2 : 3)
      XCTAssertTrue((0...1).contains(x.progress))
    }
  }
}

extension DatingTests {
  func testPastTerm() {
    let result = Dating(.term, date: day("2024-02-29"), today: day("2024-03-01"), zone: zone)
    XCTAssertEqual(result.remaining, -1)
    XCTAssertEqual(result.progress, 1)
    XCTAssertEqual(result.weeks, 41)
  }
  func testSummerTime() {
    for (start, end) in [("2024-03-30", "2024-04-01"), ("2024-10-26", "2024-10-28")] {
      XCTAssertEqual(Dating(.period, date: day(start), today: day(end), zone: zone).days, 2)
    }
  }
  func testBeforeConception() {
    let result = Dating(.period, date: day("2024-01-01"), today: day("2024-01-14"), zone: zone)
    XCTAssertEqual(result.month, 0)
    XCTAssertEqual(result.days, 13)
  }
  func testEndOfMonth() {
    let result = Dating(.conception, date: day("2024-01-31"), today: day("2024-02-29"), zone: zone)
    XCTAssertEqual(result.month, 2)
  }
}

extension DatingTests {
  func testWeeks() {
    XCTAssertEqual(Week.all.map(\.age), Array(1...42))
    XCTAssertEqual(Week.all.compactMap(\.source).count, 38)
    XCTAssertEqual(Week.all.compactMap(\.size).count, 37)
  }
}

extension DatingTests {
  func testBasicLeave() {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = zone
    for (count, third, days, partner) in [
      (1, false, 112, 25), (1, true, 182, 25), (2, false, 238, 32), (3, false, 322, 32),
    ] {
      let leave = Leave(term: day("2024-04-04"), babies: count, thirdOrMore: third, zone: zone)
      XCTAssertEqual(leave.partnerDays, partner)
      XCTAssertEqual(
        calendar.dateComponents([.day], from: leave.start, to: leave.resumption).day, days)
    }
  }
}

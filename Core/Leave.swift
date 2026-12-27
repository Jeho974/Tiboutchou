import Foundation

struct Leave {
  let before: Int
  let after: Int
  let partnerDays: Int
  let start: Date
  let resumption: Date

  init(term: Date, babies: Int, thirdOrMore: Bool, zone: TimeZone) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = zone
    switch babies {
    case 3...: (before, after) = (24, 22)
    case 2: (before, after) = (12, 22)
    default: (before, after) = thirdOrMore ? (8, 18) : (6, 10)
    }
    partnerDays = babies > 1 ? 32 : 25
    let day = calendar.startOfDay(for: term)
    start = calendar.date(byAdding: .day, value: -7 * before, to: day)!
    resumption = calendar.date(byAdding: .day, value: 7 * after, to: day)!
  }
}

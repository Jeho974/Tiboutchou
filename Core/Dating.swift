import Foundation

enum Method: String, CaseIterable {
    case period = "Dernières règles", conception = "Conception", term = "Terme prévu"
    case scan = "Échographie", transfer = "Transfert FIV"
}

struct Dating {
    let days: Int
    let due: Date
    let month: Int
    var weeks: Int { days / 7 }
    var remaining: Int { 287 - days }
    var progress: Double { min(1, max(0, Double(days)/287)) }
    var trimester: Int { days < 98 ? 1 : days < 196 ? 2 : 3 }

    init(_ method: Method, date: Date, age: Int = 0, today: Date, zone: TimeZone) {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = zone
        let offset: Int
        switch method {
        case .period: offset = 0
        case .conception: offset = 14
        case .term: offset = 287
        case .scan: offset = age
        case .transfer: offset = 14 + age
        }
        let start = c.date(byAdding: .day, value: -offset, to: c.startOfDay(for: date))!
        let now = c.startOfDay(for: today)
        days = c.dateComponents([.day], from: start, to: now).day!
        due = c.date(byAdding: .day, value: 287, to: start)!
        let conception = c.date(byAdding: .day, value: 14, to: start)!
        month = now < conception ? 0 : 1 + c.dateComponents([.month], from: conception, to: now).month!
    }
}

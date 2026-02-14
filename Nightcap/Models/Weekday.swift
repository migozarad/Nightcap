import Foundation

enum Weekday: Int, Codable, CaseIterable, Identifiable, Comparable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

    var id: Int { rawValue }

    var displayName: String {
        Calendar.current.weekdaySymbols[rawValue - 1]
    }

    var shortName: String {
        Calendar.current.shortWeekdaySymbols[rawValue - 1]
    }

    static var orderedForDisplay: [Weekday] {
        [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
    }

    static func < (lhs: Weekday, rhs: Weekday) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

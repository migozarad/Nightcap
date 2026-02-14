import Foundation

enum NextOccurrence {
    static func nextDate(from config: ScheduleConfig, after date: Date = Date()) -> Date? {
        guard config.isEffectivelyEnabled,
              let (hour, minute) = config.timeComponents else { return nil }

        let calendar = Calendar.current

        for dayOffset in 0..<8 {
            guard let candidate = calendar.date(byAdding: .day, value: dayOffset, to: date) else { continue }
            let weekdayValue = calendar.component(.weekday, from: candidate)
            guard let weekday = Weekday(rawValue: weekdayValue),
                  config.daysOfWeek.contains(weekday) else { continue }

            var components = calendar.dateComponents([.year, .month, .day], from: candidate)
            components.hour = hour
            components.minute = minute
            components.second = 0

            guard let shutdownDate = calendar.date(from: components) else { continue }
            if shutdownDate > date {
                return shutdownDate
            }
        }
        return nil
    }

    static func countdownStartDate(for shutdownDate: Date, countdownSeconds: Int) -> Date {
        shutdownDate.addingTimeInterval(-Double(countdownSeconds))
    }
}

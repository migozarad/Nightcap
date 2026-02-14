import Foundation

struct ScheduleConfig: Codable, Equatable {
    var scheduleEnabled: Bool = false
    var daysOfWeek: Set<Weekday> = []
    var timeOfDay: String = "23:00"
    var strictModeEnabled: Bool = false
    var countdownMinutes: Int = 5

    private static let userDefaultsKey = "scheduleConfig"

    var isEffectivelyEnabled: Bool {
        scheduleEnabled && !daysOfWeek.isEmpty
    }

    var timeComponents: (hour: Int, minute: Int)? {
        let parts = timeOfDay.split(separator: ":")
        guard parts.count == 2,
              let hour = Int(parts[0]),
              let minute = Int(parts[1]) else { return nil }
        return (hour, minute)
    }

    static func load() -> ScheduleConfig {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let config = try? JSONDecoder().decode(ScheduleConfig.self, from: data)
        else {
            return ScheduleConfig()
        }
        return config
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: Self.userDefaultsKey)
    }
}

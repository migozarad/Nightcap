import SwiftUI

struct SettingsWindow: View {
    @Bindable var appState: AppState

    var body: some View {
        VStack(spacing: 0) {
            Form {
                Section {
                    Toggle(String(localized: "settings.schedule_enabled"), isOn: $appState.config.scheduleEnabled)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("settings.days")
                            .font(.headline)

                        HStack(spacing: 6) {
                            ForEach(Weekday.orderedForDisplay) { day in
                                Toggle(day.shortName, isOn: dayBinding(for: day))
                                    .toggleStyle(.button)
                            }
                        }

                        if appState.config.daysOfWeek.isEmpty {
                            Text("settings.days_hint")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    DatePicker(
                        String(localized: "settings.time"),
                        selection: timeBinding,
                        displayedComponents: .hourAndMinute
                    )

                    Stepper(
                        String(localized: "settings.countdown \(appState.config.countdownMinutes)"),
                        value: $appState.config.countdownMinutes,
                        in: 1...30
                    )
                }

                Section {
                    Toggle(String(localized: "menu.force_mode"), isOn: $appState.config.forceModeEnabled)
                    Text("settings.force_mode_help")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)

            HStack(spacing: 4) {
                Text("v\(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?").\(gitBuildNumber)")
                    .foregroundColor(.gray)
                Text("·")
                    .foregroundColor(.gray)
                Link("Aintsoft.com", destination: URL(string: "https://aintsoft.com")!)
            }
                .font(.caption)
                .frame(maxWidth: .infinity)
                .padding(.top, -15)
                .padding(.bottom, 10)
        }
        .frame(minWidth: 360, minHeight: 300)
        .onChange(of: appState.config) {
            appState.reschedule()
        }
    }

    private func dayBinding(for day: Weekday) -> Binding<Bool> {
        Binding(
            get: { appState.config.daysOfWeek.contains(day) },
            set: { isOn in
                if isOn {
                    appState.config.daysOfWeek.insert(day)
                } else {
                    appState.config.daysOfWeek.remove(day)
                }
            }
        )
    }

    private var timeBinding: Binding<Date> {
        Binding(
            get: {
                guard let (hour, minute) = appState.config.timeComponents else {
                    return Calendar.current.startOfDay(for: Date())
                }
                var comps = DateComponents()
                comps.hour = hour
                comps.minute = minute
                return Calendar.current.date(from: comps) ?? Date()
            },
            set: { newDate in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                let hour = comps.hour ?? 0
                let minute = comps.minute ?? 0
                appState.config.timeOfDay = String(format: "%02d:%02d", hour, minute)
            }
        )
    }
}

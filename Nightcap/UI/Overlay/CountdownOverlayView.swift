import SwiftUI

struct CountdownOverlayView: View {
    @Bindable var appState: AppState
    @State private var isHovering = false

    var body: some View {
        ZStack {
            // Sphere backdrop
            Ellipse()
                .fill(
                    EllipticalGradient(
                        stops: [
                            .init(color: .black.opacity(0.9), location: 0.0),
                            .init(color: .black.opacity(0.8), location: 0.35),
                            .init(color: .black.opacity(0.5), location: 0.55),
                            .init(color: .black.opacity(0.15), location: 0.8),
                            .init(color: .clear, location: 1.0),
                        ],
                        center: .center
                    )
                )

            VStack(spacing: 16) {
                if let date = appState.scheduledShutdownDate {
                    let formatter = DateFormatter.shortTime
                    Text("overlay.scheduled_at \(formatter.string(from: date))")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .textCase(.uppercase)
                        .tracking(2)
                        .foregroundStyle(.secondary)
                }

                Text(timerText)
                    .font(.system(size: 64, weight: .bold, design: .default))
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())
                    .accessibilityLabel(String(localized: "overlay.shutdown_in") + " " + timerText)

                Button {
                    appState.scheduleService?.shutdownNow()
                } label: {
                    Text("overlay.shutdown_now")
                        .font(.title3)
                        .fontWeight(.medium)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.tint(isHovering ? .red.opacity(0.6) : .red).interactive())
                .onHover { hovering in
                    withAnimation(.easeOut(duration: 0.15)) {
                        isHovering = hovering
                    }
                }
                .accessibilityLabel(String(localized: "overlay.shutdown_now"))
            }
        }
        .transition(.opacity)
        .animation(.default, value: appState.countdownSecondsRemaining)
    }

    private var timerText: String {
        let minutes = appState.countdownSecondsRemaining / 60
        let seconds = appState.countdownSecondsRemaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

private extension DateFormatter {
    static let shortTime: DateFormatter = {
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        return f
    }()
}

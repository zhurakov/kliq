import SwiftUI

struct StatsSettingsView: View {
    @Environment(StatsManager.self) private var stats
    @Environment(AppState.self) private var state
    @State private var confirmingReset = false

    var body: some View {
        SettingsForm {
            SettingsSection("Private by design") {
                Label("Usage statistics are disabled", systemImage: "hand.raised")
                Text("Kliq does not record keys, clicks, input history, or usage counts. Only your app preferences are saved on this Mac.")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

import SwiftUI
import SwiftData

@main
struct WorkoutRewardsApp: App {
    @State private var store = RewardsStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .task { await store.refresh() }
        }
        .modelContainer(for: [DrumSession.self, SpendEntry.self])
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            WeekView()
                .tabItem { Label("Week", systemImage: "target") }
            MonthView()
                .tabItem { Label("Month", systemImage: "calendar") }
            LogDrumView()
                .tabItem { Label("Drums", systemImage: "music.note") }
            RewardsView()
                .tabItem { Label("Rewards", systemImage: "gift") }
        }
    }
}

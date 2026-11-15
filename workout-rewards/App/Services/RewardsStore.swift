import Foundation
import Observation
import RewardsCore

@MainActor
@Observable
final class RewardsStore {
    var workouts: [Session] = []
    var errorMessage: String?

    let calculator = RewardCalculator()
    private let health = HealthKitService()

    /// Pull recent workouts from HealthKit (covers the current and previous month).
    func refresh() async {
        do {
            try await health.requestAuthorization()
            let since = Calendar.current.date(byAdding: .month, value: -2, to: .now) ?? .distantPast
            workouts = try await health.workouts(since: since)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func sessions(drums: [DrumSession]) -> [Session] {
        workouts + drums.map { Session(category: .drum, start: $0.start, duration: $0.duration) }
    }
}

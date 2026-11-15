import Foundation
import HealthKit
import RewardsCore

/// Reads workouts (Apple Fitness / Apple Watch / any app writing HKWorkout) from HealthKit.
struct HealthKitService {
    private let store = HKHealthStore()

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    func requestAuthorization() async throws {
        guard isAvailable else { return }
        try await store.requestAuthorization(toShare: [], read: [HKObjectType.workoutType()])
    }

    /// Workouts started on or after `since`, as RewardsCore sessions.
    func workouts(since: Date) async throws -> [Session] {
        guard isAvailable else { return [] }
        let predicate = HKQuery.predicateForSamples(withStart: since, end: nil, options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: HKObjectType.workoutType(),
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sort]
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let sessions = (samples as? [HKWorkout] ?? []).map {
                    Session(category: .workout, start: $0.startDate, duration: $0.duration)
                }
                continuation.resume(returning: sessions)
            }
            store.execute(query)
        }
    }
}

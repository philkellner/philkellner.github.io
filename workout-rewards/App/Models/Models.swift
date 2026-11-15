import Foundation
import SwiftData

/// Drum practice logged in-app (Melodics has no public API / HealthKit export).
@Model
final class DrumSession {
    var start: Date
    var duration: TimeInterval

    init(start: Date, duration: TimeInterval) {
        self.start = start
        self.duration = duration
    }
}

/// Money you've marked as spent from your reward balance.
@Model
final class SpendEntry {
    var date: Date
    var amount: Decimal
    var note: String

    init(date: Date = .now, amount: Decimal, note: String) {
        self.date = date
        self.amount = amount
        self.note = note
    }
}

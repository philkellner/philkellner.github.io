import Foundation

public enum Category: String, Codable, CaseIterable, Sendable {
    case workout
    case drum
}

/// A single practice or workout, from any source.
public struct Session: Equatable, Sendable {
    public let category: Category
    public let start: Date
    public let duration: TimeInterval

    public init(category: Category, start: Date, duration: TimeInterval) {
        self.category = category
        self.start = start
        self.duration = duration
    }
}

/// Base + weekly bonus reward rules.
///
/// Defaults: $6 per qualifying session (first 4 per category per week),
/// plus a $10 bonus per category when you hit 4 in a week.
/// Max/week = 2 * (4*6 + 10) = $68  ->  ~$294.67/month, under the $300 cap.
public struct RewardRules: Equatable, Sendable {
    public var minimumDuration: TimeInterval
    public var weeklyTarget: Int
    public var baseRate: Decimal
    public var weeklyBonus: Decimal
    public var monthlyCap: Decimal

    public init(
        minimumDuration: TimeInterval = 20 * 60,
        weeklyTarget: Int = 4,
        baseRate: Decimal = 6,
        weeklyBonus: Decimal = 10,
        monthlyCap: Decimal = 300
    ) {
        self.minimumDuration = minimumDuration
        self.weeklyTarget = weeklyTarget
        self.baseRate = baseRate
        self.weeklyBonus = weeklyBonus
        self.monthlyCap = monthlyCap
    }

    public static let standard = RewardRules()
}

public extension Calendar {
    /// Gregorian calendar whose weeks start on Monday.
    static var mondayFirst: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        return c
    }
}

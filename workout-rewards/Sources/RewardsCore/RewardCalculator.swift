import Foundation

/// One credited reward. Session payouts land on the session's date;
/// the weekly bonus lands on the date of the session that hit the target.
public struct Payout: Equatable, Sendable, Identifiable {
    public enum Kind: String, Sendable {
        case session
        case weeklyBonus
    }

    public let date: Date
    public let category: Category
    public let kind: Kind
    public let amount: Decimal

    public var id: String {
        "\(category.rawValue)-\(kind.rawValue)-\(date.timeIntervalSince1970)"
    }

    public init(date: Date, category: Category, kind: Kind, amount: Decimal) {
        self.date = date
        self.category = category
        self.kind = kind
        self.amount = amount
    }
}

public struct RewardCalculator: Sendable {
    public var rules: RewardRules
    public var calendar: Calendar

    public init(rules: RewardRules = .standard, calendar: Calendar = .mondayFirst) {
        self.rules = rules
        self.calendar = calendar
    }

    private struct WeekKey: Hashable {
        let category: Category
        let weekStart: Date
    }

    /// Sessions that meet the minimum duration.
    public func qualifying(_ sessions: [Session]) -> [Session] {
        sessions.filter { $0.duration >= rules.minimumDuration }
    }

    /// All payouts for the given sessions. Only the first `weeklyTarget`
    /// qualifying sessions per category per week pay the base rate.
    public func payouts(for sessions: [Session]) -> [Payout] {
        var counts: [WeekKey: Int] = [:]
        var result: [Payout] = []

        for s in qualifying(sessions).sorted(by: { $0.start < $1.start }) {
            guard let week = calendar.dateInterval(of: .weekOfYear, for: s.start) else { continue }
            let key = WeekKey(category: s.category, weekStart: week.start)
            let n = (counts[key] ?? 0) + 1
            counts[key] = n
            guard n <= rules.weeklyTarget else { continue }

            result.append(Payout(date: s.start, category: s.category, kind: .session, amount: rules.baseRate))
            if n == rules.weeklyTarget {
                result.append(Payout(date: s.start, category: s.category, kind: .weeklyBonus, amount: rules.weeklyBonus))
            }
        }
        return result
    }

    /// Qualifying session counts per category for the week containing `date`.
    public func weekProgress(containing date: Date, sessions: [Session]) -> [Category: Int] {
        var progress = Dictionary(uniqueKeysWithValues: Category.allCases.map { ($0, 0) })
        guard let week = calendar.dateInterval(of: .weekOfYear, for: date) else { return progress }
        for s in qualifying(sessions) where week.contains(s.start) {
            progress[s.category, default: 0] += 1
        }
        return progress
    }

    /// Earned in the week containing `date`.
    public func weekEarned(containing date: Date, payouts: [Payout]) -> Decimal {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: date) else { return 0 }
        return payouts.filter { week.contains($0.date) }.reduce(Decimal(0)) { $0 + $1.amount }
    }

    /// Earned in the month containing `date`, capped at the monthly budget.
    public func monthEarned(containing date: Date, payouts: [Payout]) -> Decimal {
        guard let month = calendar.dateInterval(of: .month, for: date) else { return 0 }
        let total = payouts.filter { month.contains($0.date) }.reduce(Decimal(0)) { $0 + $1.amount }
        return min(total, rules.monthlyCap)
    }
}

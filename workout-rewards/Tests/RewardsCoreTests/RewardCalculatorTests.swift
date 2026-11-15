import XCTest
@testable import RewardsCore

final class RewardCalculatorTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar.mondayFirst
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()

    private var calc: RewardCalculator { RewardCalculator(calendar: calendar) }

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 8) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    private func session(_ c: Category, _ d: Date, minutes: Double = 30) -> Session {
        Session(category: c, start: d, duration: minutes * 60)
    }

    func testShortSessionsDoNotPay() {
        let p = calc.payouts(for: [session(.workout, date(2025, 9, 1), minutes: 19)])
        XCTAssertTrue(p.isEmpty)
    }

    func testTwentyMinutesExactlyPays() {
        let p = calc.payouts(for: [session(.drum, date(2025, 9, 1), minutes: 20)])
        XCTAssertEqual(p.map(\.amount), [6])
    }

    func testFourWorkoutsEarnBasePlusBonus() {
        let sessions = (0..<4).map { session(.workout, date(2025, 9, 1, 8 + $0)) }
        let total = calc.payouts(for: sessions).reduce(Decimal(0)) { $0 + $1.amount }
        XCTAssertEqual(total, 34) // 4*6 + 10
    }

    func testFifthSessionInWeekPaysNothing() {
        let sessions = (0..<5).map { session(.workout, date(2025, 9, 1, 8 + $0)) }
        let total = calc.payouts(for: sessions).reduce(Decimal(0)) { $0 + $1.amount }
        XCTAssertEqual(total, 34)
    }

    func testPerfectWeekBothCategories() {
        var sessions: [Session] = []
        for i in 0..<4 {
            sessions.append(session(.workout, date(2025, 9, 1, 8 + i)))
            sessions.append(session(.drum, date(2025, 9, 1, 14 + i)))
        }
        let p = calc.payouts(for: sessions)
        XCTAssertEqual(p.reduce(Decimal(0)) { $0 + $1.amount }, 68)
        XCTAssertEqual(calc.weekEarned(containing: date(2025, 9, 3), payouts: p), 68)
    }

    func testCountersResetEachWeek() {
        // 3 sessions the week of Sep 1, 3 the week of Sep 8: no bonus either week.
        let sessions = (0..<3).map { session(.workout, date(2025, 9, 1, 8 + $0)) }
            + (0..<3).map { session(.workout, date(2025, 9, 8, 8 + $0)) }
        let total = calc.payouts(for: sessions).reduce(Decimal(0)) { $0 + $1.amount }
        XCTAssertEqual(total, 36)
    }

    func testMonthlyCap() {
        // September 2025 has five Mondays; five perfect weeks = $340 -> capped at $300.
        var sessions: [Session] = []
        for day in [1, 8, 15, 22, 29] {
            for i in 0..<4 {
                sessions.append(session(.workout, date(2025, 9, day, 6 + i)))
                sessions.append(session(.drum, date(2025, 9, day, 14 + i)))
            }
        }
        let p = calc.payouts(for: sessions)
        XCTAssertEqual(calc.monthEarned(containing: date(2025, 9, 15), payouts: p), 300)
    }

    func testWeekProgressCountsOnlyQualifying() {
        let sessions = [
            session(.workout, date(2025, 9, 1)),
            session(.workout, date(2025, 9, 2), minutes: 10),
            session(.drum, date(2025, 9, 3)),
            session(.drum, date(2025, 9, 9)) // next week
        ]
        let progress = calc.weekProgress(containing: date(2025, 9, 4), sessions: sessions)
        XCTAssertEqual(progress[.workout], 1)
        XCTAssertEqual(progress[.drum], 1)
    }
}

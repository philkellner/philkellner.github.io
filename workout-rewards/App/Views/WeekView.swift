import SwiftUI
import SwiftData
import RewardsCore

struct WeekView: View {
    @Environment(RewardsStore.self) private var store
    @Query private var drums: [DrumSession]

    var body: some View {
        let sessions = store.sessions(drums: drums)
        let calc = store.calculator
        let progress = calc.weekProgress(containing: .now, sessions: sessions)
        let payouts = calc.payouts(for: sessions)
        let target = calc.rules.weeklyTarget

        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    HStack(spacing: 32) {
                        ProgressRing(title: "Workouts", icon: "figure.run",
                                     count: progress[.workout] ?? 0, target: target, tint: .green)
                        ProgressRing(title: "Drums", icon: "music.note",
                                     count: progress[.drum] ?? 0, target: target, tint: .orange)
                    }
                    VStack(spacing: 4) {
                        Text("Earned this week").font(.subheadline).foregroundStyle(.secondary)
                        Text(calc.weekEarned(containing: .now, payouts: payouts), format: .currency(code: "USD"))
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                        Text("Max \(maxWeekly(calc.rules), format: .currency(code: "USD")) · \(Int(calc.rules.minimumDuration / 60))+ min sessions count")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    if let error = store.errorMessage {
                        Text(error).font(.footnote).foregroundStyle(.red)
                    }
                }
                .padding()
            }
            .navigationTitle("This Week")
            .refreshable { await store.refresh() }
        }
    }

    private func maxWeekly(_ r: RewardRules) -> Decimal {
        Decimal(Category.allCases.count) * (Decimal(r.weeklyTarget) * r.baseRate + r.weeklyBonus)
    }
}

struct ProgressRing: View {
    let title: String
    let icon: String
    let count: Int
    let target: Int
    let tint: Color

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle().stroke(tint.opacity(0.2), lineWidth: 14)
                Circle()
                    .trim(from: 0, to: min(1, Double(count) / Double(max(target, 1))))
                    .stroke(tint, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack {
                    Image(systemName: icon)
                    Text("\(count)/\(target)").font(.title2.bold())
                }
            }
            .frame(width: 130, height: 130)
            Text(title).font(.headline)
        }
    }
}

import SwiftUI
import SwiftData
import RewardsCore

struct MonthView: View {
    @Environment(RewardsStore.self) private var store
    @Query private var drums: [DrumSession]

    var body: some View {
        let calc = store.calculator
        let payouts = calc.payouts(for: store.sessions(drums: drums))
        let earned = calc.monthEarned(containing: .now, payouts: payouts)
        let cap = calc.rules.monthlyCap
        let monthInterval = calc.calendar.dateInterval(of: .month, for: .now)
        let thisMonth = payouts
            .filter { monthInterval?.contains($0.date) ?? false }
            .sorted { $0.date > $1.date }

        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(earned, format: .currency(code: "USD"))
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                        ProgressView(value: NSDecimalNumber(decimal: earned).doubleValue,
                                     total: NSDecimalNumber(decimal: cap).doubleValue)
                        Text("of \(cap, format: .currency(code: "USD")) monthly budget")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                Section("Payouts") {
                    ForEach(thisMonth) { p in
                        HStack {
                            Image(systemName: p.category == .workout ? "figure.run" : "music.note")
                            VStack(alignment: .leading) {
                                Text(p.kind == .weeklyBonus ? "Weekly bonus" : (p.category == .workout ? "Workout" : "Drum practice"))
                                Text(p.date, format: .dateTime.weekday().month().day())
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(p.amount, format: .currency(code: "USD"))
                        }
                    }
                }
            }
            .navigationTitle("This Month")
        }
    }
}

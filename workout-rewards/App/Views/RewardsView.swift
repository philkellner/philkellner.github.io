import SwiftUI
import SwiftData
import RewardsCore

/// Ledger: earned this month minus what you've marked as spent.
/// The app can't move money; you spend it yourself, then record it here.
/// Unspent balance does not roll over (it resets each month).
struct RewardsView: View {
    @Environment(RewardsStore.self) private var store
    @Environment(\.modelContext) private var context
    @Query private var drums: [DrumSession]
    @Query(sort: \SpendEntry.date, order: .reverse) private var spends: [SpendEntry]

    @State private var showingAdd = false
    @State private var amountText = ""
    @State private var note = ""

    var body: some View {
        let calc = store.calculator
        let payouts = calc.payouts(for: store.sessions(drums: drums))
        let earned = calc.monthEarned(containing: .now, payouts: payouts)
        let month = calc.calendar.dateInterval(of: .month, for: .now)
        let monthSpends = spends.filter { month?.contains($0.date) ?? false }
        let spent = monthSpends.reduce(Decimal(0)) { $0 + $1.amount }
        let available = earned - spent

        NavigationStack {
            List {
                Section {
                    LabeledContent("Earned", value: earned.formatted(.currency(code: "USD")))
                    LabeledContent("Spent", value: spent.formatted(.currency(code: "USD")))
                    LabeledContent("Available") {
                        Text(available, format: .currency(code: "USD")).bold()
                            .foregroundStyle(available < 0 ? .red : .primary)
                    }
                }
                Section("Spent this month") {
                    ForEach(monthSpends) { s in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(s.note.isEmpty ? "Reward" : s.note)
                                Text(s.date, format: .dateTime.month().day()).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(s.amount, format: .currency(code: "USD"))
                        }
                    }
                    .onDelete { offsets in offsets.forEach { context.delete(monthSpends[$0]) } }
                }
            }
            .navigationTitle("Rewards")
            .toolbar {
                Button("Spend", systemImage: "plus") { showingAdd = true }
            }
            .alert("Spend reward", isPresented: $showingAdd) {
                TextField("Amount", text: $amountText).keyboardType(.decimalPad)
                TextField("What for?", text: $note)
                Button("Save") {
                    if let amount = Decimal(string: amountText), amount > 0 {
                        context.insert(SpendEntry(amount: amount, note: note))
                    }
                    amountText = ""; note = ""
                }
                Button("Cancel", role: .cancel) { amountText = ""; note = "" }
            }
        }
    }
}

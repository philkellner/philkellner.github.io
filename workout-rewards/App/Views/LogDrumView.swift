import SwiftUI
import SwiftData

struct LogDrumView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DrumSession.start, order: .reverse) private var drums: [DrumSession]

    @State private var timerStart: Date?
    @State private var manualMinutes = 20
    @State private var manualDate = Date.now

    var body: some View {
        NavigationStack {
            Form {
                Section("Timer") {
                    if let timerStart {
                        TimelineView(.periodic(from: timerStart, by: 1)) { ctx in
                            let secs = Int(ctx.date.timeIntervalSince(timerStart))
                            Text(String(format: "%02d:%02d", secs / 60, secs % 60))
                                .font(.system(size: 44, weight: .bold, design: .monospaced))
                        }
                        Button("Stop & save", role: .destructive) {
                            let end = Date.now
                            context.insert(DrumSession(start: timerStart, duration: end.timeIntervalSince(timerStart)))
                            self.timerStart = nil
                        }
                    } else {
                        Button("Start practice") { timerStart = .now }
                    }
                }
                Section("Add manually (e.g. after a Melodics lesson)") {
                    DatePicker("When", selection: $manualDate)
                    Stepper("\(manualMinutes) min", value: $manualMinutes, in: 1...240, step: 5)
                    Button("Save session") {
                        context.insert(DrumSession(start: manualDate, duration: Double(manualMinutes) * 60))
                    }
                }
                Section("History") {
                    ForEach(drums) { d in
                        HStack {
                            Text(d.start, format: .dateTime.month().day().hour().minute())
                            Spacer()
                            Text("\(Int(d.duration / 60)) min").foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { offsets in offsets.forEach { context.delete(drums[$0]) } }
                }
            }
            .navigationTitle("Drum Practice")
        }
    }
}

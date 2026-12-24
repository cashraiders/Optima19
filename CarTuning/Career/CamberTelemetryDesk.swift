import SwiftUI

struct CamberTelemetryDesk: View {
    @EnvironmentObject private var garage: AlloyGarageStore
    @State private var circuit: String?
    @State private var query = ""

    var body: some View {
        let book = garage.careerLedger.lapNotebook ?? CamberLapNotebook()
        FoundryPageFrame("Circuit engineering", "Lap notebook") {
            if book.traces.isEmpty {
                firstSession()
            } else {
                highlight(book)
                filters(book)
                sessions(book)
            }
        }
    }

    private func firstSession() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                FoundrySectionHead(name: "Record a baseline")
                FoundryEquipment.lowerCaption("Complete a test lap or a race to record your setup, elapsed time and shift precision. The notebook keeps your latest 120 runs.")
                NavigationLink { FoundryTrackScreen() } label: { FoundryActionLabel(name: "Open test track") }
                    .buttonStyle(.plain)
            }
        }
    }

    private func highlight(_ book: CamberLapNotebook) -> some View {
        let improvement = book.latestImprovement()
        let featured = improvement ?? book.traces[0]
        return NavigationLink {
            CamberTelemetryRun(trace: featured, book: book)
        } label: {
            FoundryBlock {
                VStack(alignment: .leading, spacing: 8) {
                    FoundryKicker(improvement == nil ? "Latest recorded run" : "Latest personal improvement", color: FoundryInk.copper)
                    Text(featured.circuitName()).font(FoundryInk.title(30))
                    HStack {
                        FoundryMetric(title: "Lap", value: FoundryInk.seconds(featured.seconds))
                        FoundryMetric(title: "Avg. speed", value: String(format: "%.1f km/h", featured.meanSpeed()))
                    }
                }
            }
        }.buttonStyle(.plain)
    }

    private func filters(_ book: CamberLapNotebook) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Menu {
                Button("All circuits") { circuit = nil }
                ForEach(book.venues()) { item in Button(item.name) { circuit = item.id } }
            } label: {
                Label(circuit.flatMap { AlloyCatalog.circuitIndex[$0]?.name } ?? "All circuits", systemImage: "point.3.connected.trianglepath.dotted")
                    .font(.subheadline.weight(.semibold))
            }
            HStack {
                Image(systemName: "magnifyingglass")
                TextField("Search car, circuit or event", text: $query).submitLabel(.search)
            }.padding(12).background(FoundryInk.paper, in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func sessions(_ book: CamberLapNotebook) -> some View {
        let laps = book.laps(circuitID: circuit, query: query)
        return LazyVStack(alignment: .leading, spacing: 9) {
            FoundrySectionHead(name: "Recorded runs", detail: "\(laps.count) runs")
            if laps.isEmpty { FoundryEquipment.lowerCaption("No runs match these filters.") }
            ForEach(laps) { lap in
                NavigationLink { CamberTelemetryRun(trace: lap, book: book) } label: {
                    FoundryBlock(inset: 13) {
                        HStack(spacing: 8) {
                            VStack(alignment: .leading, spacing: 3) {
                                FoundryKicker(lap.circuitName())
                                Text(lap.vehicle).font(.headline)
                                Text(lap.recorded.formatted(.dateTime.month(.abbreviated).day().hour().minute().locale(Locale(identifier: "en_US"))))
                                    .font(.caption).foregroundStyle(FoundryInk.secondary)
                            }
                            Spacer()
                            Text(FoundryInk.seconds(lap.seconds)).font(FoundryInk.mono(12))
                        }
                    }
                }.buttonStyle(.plain)
            }
        }
    }
}

struct CamberTelemetryRun: View {
    let trace: CamberLapTrace
    let book: CamberLapNotebook
    @State private var referenceID: UUID?

    var body: some View {
        FoundryPageFrame(trace.event, trace.circuitName()) {
            runSummary()
            shiftPlot()
            driverNotes()
            referencePicker()
            if let comparison = comparison() { comparisonCard(comparison) }
        }
    }

    private func runSummary() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                Text(trace.vehicle).font(FoundryInk.title(28))
                HStack {
                    FoundryMetric(title: "Lap time", value: FoundryInk.seconds(trace.seconds))
                    FoundryMetric(title: "Avg. speed", value: String(format: "%.1f km/h", trace.meanSpeed()))
                }
                FoundryEquipment.statRow(trace.startingSpec)
                if let fastest = book.fastest(on: trace.circuitID) {
                    FoundryFactLine(label: "Fastest notebook lap", value: FoundryInk.seconds(fastest.seconds))
                }
            }
        }
    }

    private func shiftPlot() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                FoundrySectionHead(name: "Shift trace", detail: "Precision")
                ForEach(trace.shifts.indices, id: \.self) { i in
                    HStack(spacing: 9) {
                        Text("Shift \(i + 1)").font(.caption).frame(width: 50, alignment: .leading)
                        ProgressView(value: Double(trace.shifts[i]), total: 100).tint(CamberInk.copper)
                        Text("\(trace.shifts[i])%").font(.caption.monospacedDigit()).frame(minWidth: 33, alignment: .trailing)
                    }
                }
            }
        }
    }

    private func driverNotes() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: "Driver notes")
                FoundryFactLine(label: "Average precision", value: String(format: "%.1f%%", trace.meanPrecision()))
                FoundryFactLine(label: "Shift spread (standard deviation)", value: String(format: "%.1f pts", trace.smoothness()))
                if let soft = trace.weakestGate(), let peak = trace.strongestGate(), trace.shifts[soft] != trace.shifts[peak] {
                    FoundryFactLine(label: "Most room to improve", value: "Shift \(soft + 1)")
                    FoundryFactLine(label: "Strongest shift", value: "Shift \(peak + 1)")
                }
                if let headroom = trace.availableGain() {
                    FoundryFactLine(label: "Gain with perfect shifts (estimate)", value: FoundryInk.seconds(headroom))
                }
            }
        }
    }

    private func reference() -> CamberLapTrace? {
        if let referenceID { return book.comparable(to: trace).first { $0.id == referenceID } }
        return book.earlierReference(for: trace)
    }

    private func comparison() -> CamberLapComparison? { CamberLapComparison(reference(), trace) }

    private func referencePicker() -> some View {
        let options = book.comparable(to: trace)
        return VStack(alignment: .leading, spacing: 9) {
            FoundrySectionHead(name: "Reference lap")
            if options.isEmpty {
                FoundryEquipment.lowerCaption("Complete another lap on this circuit to compare runs.")
            } else {
                Menu {
                    ForEach(options) { lap in
                        Button(referenceTitle(lap)) { referenceID = lap.id }
                    }
                } label: {
                    FoundryActionLabel(name: reference().map(referenceTitle) ?? "Choose a reference lap", symbol: "chevron.up.chevron.down", prominent: false)
                }
            }
        }
    }

    private func referenceTitle(_ lap: CamberLapTrace) -> String {
        lap.vehicle + " · " + FoundryInk.seconds(lap.seconds) + " · " +
            lap.recorded.formatted(.dateTime.month(.abbreviated).day().hour().minute().second().locale(Locale(identifier: "en_US")))
    }

    private func comparisonCard(_ comparison: CamberLapComparison) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: "Change from reference")
                FoundryFactLine(label: "Elapsed time", value: signed(comparison.lapDelta, unit: "s"))
                FoundryFactLine(label: "Average speed", value: signed(comparison.speedDelta, unit: "km/h"))
                FoundryFactLine(label: "Mean shift precision", value: signed(comparison.shiftDelta, unit: "pts"))
                if let setup = comparison.setupContribution() {
                    FoundryFactLine(label: "Setup effect at reference precision", value: signed(setup, unit: "s"))
                }
                Divider()
                ForEach(Array(comparison.gateDeltas().enumerated()), id: \.offset) { index, difference in
                    FoundryFactLine(label: "Shift \(index + 1)", value: signed(Double(difference), unit: "pts", precision: 0))
                }
                forChangedStats(comparison)
            }
        }
    }

    private func forChangedStats(_ comparison: CamberLapComparison) -> some View {
        let changes = comparison.specChanges().filter { $0.1 != 0 }
        return ForEach(changes, id: \.0) { title, value in
            FoundryFactLine(label: title, value: (value > 0 ? "+" : "") + String(value))
        }
    }

    private func signed(_ value: Double, unit: String, precision: Int = 2) -> String {
        String(format: "%+.*f %@", precision, value, unit)
    }
}

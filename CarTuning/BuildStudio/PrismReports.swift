import SwiftUI

struct PrismCompareScreen: View {
    let comparison: PrismComparison
    let slot: PrismSlot
    let copy: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var circuitID = AlloyCatalog.circuits[0].id
    @State private var confirming = false

    var body: some View {
        PrismModal(eyebrow: "Specification comparison", title: "Build A / Build B") {
            verdict()
            comparisonTable()
            circuitComparison()
            billOfChanges()
            copyAction()
        }
        .confirmationDialog("Replace build " + slot.counterpart().rawValue + "?", isPresented: $confirming) {
            Button("Copy build " + slot.rawValue + " into " + slot.counterpart().rawValue) { copy(); dismiss() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func verdict() -> some View {
        FoundryBlock { FoundryEquipment.lowerCaption(comparison.verdict()) }
    }

    private func comparisonTable() -> some View {
        FoundryBlock {
            VStack(spacing: 10) {
                tableRow("Rating", "A", "B", "B − A")
                Divider()
                ForEach(PrismAxis.allCases) { axis in metricRow(axis) }
                Divider()
                tableRow("Invoice", FoundryInk.money(comparison.bench.total(comparison.a)),
                         FoundryInk.money(comparison.bench.total(comparison.b)), PrismNotation.signed(comparison.invoiceDifference()))
            }
        }
    }

    private func metricRow(_ axis: PrismAxis) -> some View {
        tableRow(axis.name, String(comparison.metric(axis, slot: .a)), String(comparison.metric(axis, slot: .b)), PrismNotation.signed(comparison.difference(axis)))
            .accessibilityLabel(axis.name + ". Highest rating: " + comparison.winner(axis))
    }

    private func tableRow(_ label: String, _ a: String, _ b: String, _ delta: String) -> some View {
        HStack(spacing: 3) {
            Text(label).font(FoundryInk.body(13, .semibold)).frame(maxWidth: .infinity, alignment: .leading)
            ForEach(Array([a,b,delta].enumerated()), id: \.offset) { _, value in
                Text(value).font(FoundryInk.mono(11)).frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    private func circuitComparison() -> some View {
        let circuit = AlloyCatalog.circuitIndex[circuitID] ?? AlloyCatalog.circuits[0]
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: "Predicted lap")
                PrismCircuitMenu(selected: $circuitID)
                tableRow("80% shifts", FoundryInk.seconds(comparison.bench.time(comparison.a, circuit: circuit, precision: 0.8)),
                         FoundryInk.seconds(comparison.bench.time(comparison.b, circuit: circuit, precision: 0.8)),
                         PrismNotation.signedTime(comparison.lapDelta(on: circuit, precision: 0.8)))
            }
        }
    }

    private func billOfChanges() -> some View {
        let changes = comparison.changedSystems()
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: "Component differences", detail: "\(changes.count)")
                ForEach(changes) { category in
                    VStack(alignment: .leading, spacing: 3) {
                        FoundryKicker(category.title + " / " + PrismNotation.signed(comparison.componentDelta(category)) + " cr")
                        Text(comparison.categoryDescription(category)).font(FoundryInk.body(14))
                    }
                }
                if changes.contains(.paint) { FoundryFactLine(label: "RGB color difference", value: "\(comparison.paintChange())%") }
            }
        }
    }

    private func copyAction() -> some View {
        Button { confirming = true } label: {
            FoundryActionLabel(name: "Copy " + slot.rawValue + " into " + slot.counterpart().rawValue, symbol: "doc.on.doc", prominent: false)
        }.buttonStyle(.plain)
    }
}

struct PrismCircuitMenu: View {
    @Binding var selected: String
    var body: some View {
        Picker("Circuit", selection: $selected) {
            ForEach(AlloyCatalog.circuits) { Text($0.name).tag($0.id) }
        }.pickerStyle(.menu)
    }
}

enum PrismReportSection: String, CaseIterable {
    case dynamics = "Track"
    case events = "Events"
    case invoice = "Cost"
    case finish = "Finish"
}

struct PrismReportScreen: View {
    let draft: PrismDraft, bench: PrismBench, focus: PrismFocus
    let races: [AlloyRace], shows: [AlloyShow]
    @State private var section = PrismReportSection.dynamics
    @State private var circuitID = AlloyCatalog.circuits[0].id
    @State private var precision = 0.8
    @State private var axis = PrismAxis.power
    @State private var showQualified = false

    var body: some View {
        PrismModal(eyebrow: bench.project.name, title: "Engineering report") {
            Picker("Report", selection: $section) {
                ForEach(PrismReportSection.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.segmented)
            switch section {
            case .dynamics: trackReport()
            case .events: eventReport()
            case .invoice: spendingReport()
            case .finish: finishReport()
            }
        }
    }

    private func forecast() -> PrismForecast { PrismForecast(draft: draft, bench: bench) }

    private func trackReport() -> some View {
        let circuit = AlloyCatalog.circuitIndex[circuitID] ?? AlloyCatalog.circuits[0]
        return VStack(spacing: 12) {
            FoundryBlock { VStack(alignment: .leading, spacing: 12) { PrismCircuitMenu(selected: $circuitID); precisionSlider() } }
            lapData(circuit)
            lapEnvelope(circuit)
        }
    }

    private func precisionSlider() -> some View {
        VStack(spacing: 6) {
            FoundryFactLine(label: "Shift precision", value: PrismNotation.percent(precision))
            Slider(value: $precision, in: 0...1, step: 0.05).accessibilityLabel("Assumed shift precision")
        }
    }

    private func lapData(_ circuit: AlloyCircuit) -> some View {
        let model = forecast()
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                FoundrySectionHead(name: "Simulated pace")
                FoundryFactLine(label: "Planned specification", value: FoundryInk.seconds(model.lap(circuit, precision: precision)))
                FoundryFactLine(label: "Factory specification", value: FoundryInk.seconds(model.stockLap(circuit, precision: precision)))
                FoundryFactLine(label: "Seconds saved", value: FoundryInk.seconds(model.improvement(circuit, precision: precision)))
                FoundryFactLine(label: "Average speed", value: String(format: "%.1f km/h", model.averageSpeed(circuit, precision: precision)))
                if let gap = model.personalBestGap(circuit, precision: precision) {
                    FoundryFactLine(label: "Gap to personal best", value: PrismNotation.signedTime(gap))
                }
            }
        }
    }

    private func lapEnvelope(_ circuit: AlloyCircuit) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: "Shift sensitivity", detail: FoundryInk.seconds(forecast().sensitivity(circuit)))
                ForEach([0,25,50,75,100], id: \.self) { level in
                    FoundryFactLine(label: "\(level)% precision", value: FoundryInk.seconds(forecast().lap(circuit, precision: Double(level) / 100)))
                }
            }
        }
    }

    private func eventReport() -> some View {
        VStack(spacing: 12) {
            FoundryBlock {
                VStack(spacing: 10) {
                    precisionSlider()
                    Toggle("Within target only", isOn: $showQualified).font(FoundryInk.body(14))
                }
            }
            raceTargets()
            showTargets()
        }
    }

    private func raceTargets() -> some View {
        let forecasts = forecast().raceEstimates(races, precision: precision)
        let filtered = forecasts.filter { !showQualified || $0.qualifies() }
        return VStack(spacing: 8) {
            FoundrySectionHead(name: "Race targets", detail: "\(forecasts.filter { $0.qualifies() }.count) in range")
            ForEach(filtered) { race in
                FoundryBlock {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(race.race.name).font(FoundryInk.title(21))
                        FoundryFactLine(label: "Target gap", value: race.gapText())
                        FoundryFactLine(label: "Required shifts", value: forecast().thresholdText(for: race.race))
                    }
                }
            }
        }
    }

    private func showTargets() -> some View {
        let forecasts = forecast().showEstimates(shows)
        let filtered = forecasts.filter { !showQualified || $0.qualifies() }
        return VStack(spacing: 8) {
            FoundrySectionHead(name: "Show targets", detail: "\(forecasts.filter { $0.qualifies() }.count) in range")
            ForEach(filtered) { show in
                FoundryBlock {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(show.show.name).font(FoundryInk.title(21))
                        FoundryFactLine(label: "Score / target", value: show.scoreText())
                    }
                }
            }
        }
    }

    private func spendingReport() -> some View {
        let invoice = PrismInvoice(draft: draft, bench: bench)
        return VStack(spacing: 12) {
            invoiceSummary(invoice)
            incrementalCost(invoice)
            savingOptions(invoice)
        }
    }

    private func invoiceSummary(_ invoice: PrismInvoice) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: "Invoice breakdown")
                FoundryFactLine(label: "Parts list value", value: FoundryInk.money(draft.listValue()))
                FoundryFactLine(label: "Ownership & trade savings", value: FoundryInk.money(bench.savings(draft)))
                FoundryFactLine(label: "Purchase total", value: FoundryInk.money(bench.total(draft)))
                FoundryFactLine(label: "Owned aftermarket parts", value: String(invoice.ownedCount()))
                if let largest = invoice.mostExpensive() {
                    FoundryFactLine(label: "Largest purchase", value: largest.name + " · " + PrismNotation.percent(invoice.costShare(largest.category)))
                }
            }
        }
    }

    private func incrementalCost(_ invoice: PrismInvoice) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                FoundrySectionHead(name: "Return on spend")
                Picker("Rating", selection: $axis) { ForEach(PrismAxis.allCases) { Text($0.name).tag($0) } }.pickerStyle(.segmented)
                if let perGain = invoice.costPerGain(axis), let part = invoice.greatestContributor(to: axis) {
                    FoundryFactLine(label: "Build cost per gained point", value: FoundryInk.money(Int(perGain.rounded())))
                    FoundryFactLine(label: "Largest contributor", value: part.name)
                } else { FoundryEquipment.lowerCaption("The selected build adds no points to this rating.") }
            }
        }
    }

    private func savingOptions(_ invoice: PrismInvoice) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: "Lower-cost alternatives")
                FoundryEquipment.lowerCaption("Each alternative gives the strongest focus score among cheaper options for its system.")
                ForEach(AlloyCategory.allCases) { category in
                    if let cheaper = invoice.cheaperSwap(in: category, focus: focus) {
                        let savings = bench.quote(draft.part(in: category)) - bench.quote(cheaper)
                        FoundryFactLine(label: cheaper.name, value: "Save " + FoundryInk.money(savings))
                    }
                }
            }
        }
    }

    private func finishReport() -> some View {
        let pigment = bench.paint(draft)
        let hex = draft.part(in: .paint).paintHex ?? bench.chassis.paintHex
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                swatch(hex, pigment: pigment)
                FoundryFactLine(label: "Family", value: pigment.family())
                FoundryFactLine(label: "Departure from factory color", value: "\(PrismInspection(draft, on: bench).colorDeparture())%")
                FoundryFactLine(label: "Hue", value: "\(Int(pigment.hue().rounded()))°")
                FoundryFactLine(label: "HSL saturation", value: PrismNotation.percent(pigment.saturation()))
                FoundryFactLine(label: "HSL lightness", value: PrismNotation.percent(pigment.lightness()))
                FoundryFactLine(label: "Relative luminance", value: String(format: "%.3f", pigment.luminance()))
                FoundryFactLine(label: "Contrast choice", value: pigment.inkLabel())
            }
        }
    }

    private func swatch(_ hex: String, pigment: PrismPigment) -> some View {
        RoundedRectangle(cornerRadius: 10).fill(FoundryInk.paint(hex)).frame(height: 110)
            .overlay(alignment: .bottomLeading) {
                Text("#" + hex).font(FoundryInk.mono(16)).padding(12)
                    .foregroundStyle(pigment.inkLabel() == "White lettering" ? .white : .black)
            }
    }
}

struct PrismFitReview: View {
    let draft: PrismDraft, bench: PrismBench, budget: Int, brief: PrismBrief?
    let fit: () -> AlloyAction
    @Environment(\.dismiss) private var dismiss
    @State private var outcome: AlloyAction?

    var body: some View {
        PrismModal(eyebrow: "Installation order", title: "Final invoice") {
            if let outcome { outcomePanel(outcome) }
            else {
                partsList()
                invoiceTotals()
                if let brief { certification(brief) }
                confirmation()
            }
        }
    }

    private func partsList() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundryKicker(bench.project.name)
                FoundrySectionHead(name: "Five-system build")
                ForEach(AlloyCategory.allCases) { component($0) }
            }
        }
    }

    private func component(_ category: AlloyCategory) -> some View {
        let part = draft.part(in: category)
        return FoundryFactLine(label: part.name, value: FoundryInk.money(bench.quote(part)))
    }

    private func invoiceTotals() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                FoundryFactLine(label: "Invoice total", value: FoundryInk.money(bench.total(draft)))
                FoundryFactLine(label: "Build budget", value: FoundryInk.money(budget))
                FoundryFactLine(label: "Workshop balance", value: FoundryInk.money(bench.funds))
                let invoice = PrismInvoice(draft: draft, bench: bench)
                FoundryEquipment.lowerCaption(invoice.changeSummary())
                let shortfall = invoice.missingFunds(budget: budget)
                if shortfall > 0 { FoundryFactLine(label: "Shortfall", value: FoundryInk.money(shortfall)) }
            }
        }
    }

    private func certification(_ brief: PrismBrief) -> some View {
        let ready = brief.certified(.init(draft, on: bench))
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 8) {
                FoundryKicker(brief.title)
                FoundryEquipment.lowerCaption(ready ? "This setup passes the brief. First certification earns a workshop award." : "This setup can be fitted. More work is needed to certify the brief.")
            }
        }
    }

    private func confirmation() -> some View {
        Button { outcome = fit() } label: {
            FoundryActionLabel(name: "Fit selected build · " + FoundryInk.money(bench.total(draft)), symbol: "checkmark")
        }.buttonStyle(.plain)
    }

    private func outcomePanel(_ outcome: AlloyAction) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                FoundrySectionHead(name: outcome.success ? "Build fitted" : "Installation paused")
                FoundryEquipment.lowerCaption(outcome.message)
                Button { dismiss() } label: { FoundryActionLabel(name: "Return to studio", symbol: "arrow.turn.down.left", prominent: false) }
                    .buttonStyle(.plain)
            }
        }
    }
}

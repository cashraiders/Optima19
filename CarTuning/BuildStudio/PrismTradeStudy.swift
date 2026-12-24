import SwiftUI

struct PrismTradeDesk: View {
    let draft: PrismDraft, bench: PrismBench, focus: PrismFocus, budget: Int
    let choose: (AlloyPart) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var category = AlloyCategory.engine
    @State private var measure = PrismTradeMeasure.focus
    @State private var circuitID = AlloyCatalog.circuits[0].id
    @State private var selectedID: String?
    @State private var onlyEfficient = true

    var body: some View {
        let study = makeStudy()
        let selected = study.locate(selectedID)
        PrismModal(eyebrow: "Part substitutions", title: "Trade-off study") {
            inputs()
            plotCard(study, selected: selected)
            shortcuts(study)
            decisionCard(selected, study: study)
            alternatives(study)
        }
    }

    private func makeStudy() -> PrismTradeStudy {
        let query = PrismShopQuery(draft: draft, bench: bench, category: category, focus: focus, budget: budget)
        return PrismTradeStudy(query: query, measure: measure, circuit: AlloyCatalog.circuitIndex[circuitID] ?? AlloyCatalog.circuits[0])
    }

    private func inputs() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                Picker("Vary system", selection: $category) {
                    ForEach(AlloyCategory.allCases) { Text($0.title).tag($0) }
                }
                Picker("Measure", selection: $measure) {
                    ForEach(PrismTradeMeasure.allCases) { Text($0.rawValue).tag($0) }
                }
                if measure == .pace { PrismCircuitMenu(selected: $circuitID) }
                FoundryEquipment.lowerCaption(measure.explanation())
            }
        }
        .onChange(of: category) { _, _ in selectedID = nil }
        .onChange(of: measure) { _, _ in selectedID = nil }
    }

    private func plotCard(_ study: PrismTradeStudy, selected: PrismTradePoint) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: "Cost frontier", detail: "\(study.frontier.count) efficient")
                PrismFrontierPlot(study: study, selected: selected)
                    .frame(height: 130)
                    .accessibilityLabel("Scatter chart of full invoice and \(measure.rawValue.lowercased())")
                FoundryFactLine(label: "Higher on chart", value: measure == .pace ? "Faster lap" : "Higher " + measure.rawValue.lowercased())
                FoundryFactLine(label: "Further right", value: "Higher invoice")
            }
        }
    }

    private func shortcuts(_ study: PrismTradeStudy) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 7) {
                FoundrySectionHead(name: "Buying options")
                if let point = study.strongestWithinBudget() { option("Best within budget", point) }
                if let point = study.cheapestMatch() { option("Cheapest matching current", point) }
                if let point = study.economicalImprovement() { option("First affordable improvement", point) }
                FoundryFactLine(label: "Potential savings at current rating", value: FoundryInk.money(study.savingsWithoutLoss()))
            }
        }
    }

    private func option(_ title: String, _ point: PrismTradePoint) -> some View {
        Button { selectedID = point.id } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    FoundryKicker(title)
                    Text(point.part.name).font(FoundryInk.body(14, .semibold))
                }
                Spacer()
                Image(systemName: "scope")
            }.frame(minHeight: 44).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }

    private func decisionCard(_ selected: PrismTradePoint, study: PrismTradeStudy) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 8) {
                FoundryKicker("Selected alternative")
                Text(selected.part.name).font(FoundryInk.title(25))
                FoundryFactLine(label: "Full invoice", value: FoundryInk.money(selected.invoice))
                FoundryFactLine(label: measure.rawValue, value: measure.display(selected.utility))
                FoundryFactLine(label: "Change from build", value: measure.difference(selected.utilityDelta(from: study.current)))
                tradeNotes(selected, study: study)
                Button { choose(selected.part); dismiss() } label: {
                    FoundryActionLabel(name: "Use in current draft", symbol: "checkmark")
                }.buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder private func tradeNotes(_ point: PrismTradePoint, study: PrismTradeStudy) -> some View {
        if let cheaper = study.witness(against: point) {
            FoundryEquipment.lowerCaption(cheaper.part.name + " matches or improves this choice at an equal or lower invoice.")
        } else if let earlier = study.preceding(point), let rate = point.incrementalYield(over: earlier) {
            FoundryFactLine(label: measure == .pace ? "Seconds saved per extra 1,000 cr" : "Gain per extra 1,000 cr",
                            value: String(format: "%.2f", rate))
        }
        if study.shortfall(point) > 0 {
            FoundryFactLine(label: "Above available budget", value: FoundryInk.money(study.shortfall(point)))
        }
    }

    private func alternatives(_ study: PrismTradeStudy) -> some View {
        LazyVStack(alignment: .leading, spacing: 8) {
            Toggle("Efficient choices only", isOn: $onlyEfficient)
            ForEach(study.visiblePoints(onlyEfficient: onlyEfficient)) { point in
                Button { selectedID = point.id } label: {
                    FoundryBlock(inset: 12) { FoundryFactLine(label: point.part.name, value: measure.display(point.utility) + " · " + FoundryInk.money(point.invoice)) }
                }.buttonStyle(.plain)
            }
        }
    }
}

struct PrismFrontierPlot: View {
    let study: PrismTradeStudy
    let selected: PrismTradePoint

    var body: some View {
        Canvas { context, size in
            grid(&context, size)
            curve(&context, size)
            samples(&context, size)
            marker(&context, size)
        }
        .background(FoundryInk.dark, in: RoundedRectangle(cornerRadius: 9))
    }

    private func position(_ point: PrismTradePoint, _ size: CGSize) -> CGPoint {
        CGPoint(x: 12 + study.normalizedPrice(point) * (size.width - 24),
                y: size.height - 12 - study.normalizedUtility(point) * (size.height - 24))
    }

    private func grid(_ context: inout GraphicsContext, _ size: CGSize) {
        var path = Path()
        for i in 0...4 {
            let x = 12 + (size.width - 24) * Double(i) / 4
            let y = 12 + (size.height - 24) * Double(i) / 4
            path.move(to: .init(x: x, y: 12)); path.addLine(to: .init(x: x, y: size.height - 12))
            path.move(to: .init(x: 12, y: y)); path.addLine(to: .init(x: size.width - 12, y: y))
        }
        context.stroke(path, with: .color(.white.opacity(0.13)), lineWidth: 0.6)
    }

    private func curve(_ context: inout GraphicsContext, _ size: CGSize) {
        var path = Path()
        path.addLines(study.frontier.map { position($0, size) })
        context.stroke(path, with: .color(FoundryInk.orange), lineWidth: 2)
    }

    private func marker(_ context: inout GraphicsContext, _ size: CGSize) {
        let p = position(selected, size)
        context.stroke(Path(ellipseIn: .init(x: p.x-6, y: p.y-6, width: 12, height: 12)), with: .color(FoundryInk.orange), lineWidth: 2)
    }

    private func samples(_ context: inout GraphicsContext, _ size: CGSize) {
        for point in study.points {
            let p = position(point, size)
            context.fill(Path(ellipseIn: .init(x: p.x-2, y: p.y-2, width: 4, height: 4)), with: .color(.white))
        }
    }
}

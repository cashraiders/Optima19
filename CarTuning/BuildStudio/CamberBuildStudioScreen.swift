import SwiftUI

struct CamberBuildStudioScreen: View {
    @EnvironmentObject private var garage: AlloyGarageStore
    @StateObject private var library = PrismLibrary()

    var body: some View {
        let bench = PrismBench.capture(garage)
        PrismWorkbenchDesk(bench: bench, library: library)
            .id(bench.project.id)
    }
}

enum PrismSheet: Identifiable {
    case parts(AlloyCategory), briefs, library, budget, compare, analysis, trade, trials, fit
    var id: String {
        switch self {
        case let .parts(category): "part-" + category.id
        case .briefs: "briefs"
        case .library: "library"
        case .budget: "budget"
        case .compare: "compare"
        case .analysis: "analysis"
        case .trials: "trials"
        case .trade: "trade"
        case .fit: "fit"
        }
    }
}

struct PrismWorkbenchDesk: View {
    let bench: PrismBench
    @ObservedObject var library: PrismLibrary
    @EnvironmentObject private var garage: AlloyGarageStore
    @State private var work: PrismWorkbenchFile
    @State private var sheet: PrismSheet?
    @State private var searching = false
    @State private var suggested = ""

    init(bench: PrismBench, library: PrismLibrary) {
        self.bench = bench
        self.library = library
        _work = State(initialValue: library.workbench(on: bench))
    }

    var body: some View {
        FoundryPageFrame("Engineering office", "Build studio") {
            slotHeader()
            hero()
            budgetAndFocus()
            briefCard()
            manifest()
            toolsPanel()
            installAction()
        }
        .onChange(of: work) { _, updated in library.update(updated, for: bench.project.id) }
        .onDisappear { library.update(work, for: bench.project.id); searching = false }
        .sheet(item: $sheet, content: presented)
        .task(id: searching) { if searching { await solve() } }
    }

    private func selected() -> PrismDraft { work.draft(work.active) }

    private func slotHeader() -> some View {
        HStack {
            Picker("Editing build", selection: $work.active) {
                ForEach(PrismSlot.allCases) { slot in Text("Build " + slot.rawValue).tag(slot) }
            }.pickerStyle(.segmented)
            Button { sheet = .library } label: { Image(systemName: "books.vertical").frame(width: 44, height: 44) }
                .accessibilityLabel("Blueprint library")
        }.disabled(searching)
    }

    private func hero() -> some View {
        FoundryBlock(inset: 0) {
            VStack(alignment: .leading, spacing: 0) {
                rendering()
                VStack(alignment: .leading, spacing: 9) {
                    HStack { FoundryKicker("Build " + work.active.rawValue); Spacer(); FoundryKicker(bench.chassis.bodyStyle) }
                    Text(bench.project.name).font(FoundryInk.title(28))
                    FoundryEquipment.statRow(bench.stats(selected()))
                }.padding(15)
            }
        }.clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func rendering() -> some View {
        let draft = selected()
        return FoundryElevation(paint: FoundryInk.paint(draft.part(in: .paint).paintHex ?? bench.chassis.paintHex),
                                bodyStyle: bench.chassis.bodyStyle, wheelVariant: variant(.wheels),
                                bodyVariant: variant(.body), suspensionVariant: variant(.suspension))
            .frame(height: 124).accessibilityLabel("Preview of build " + work.active.rawValue)
    }

    private func variant(_ category: AlloyCategory) -> Int {
        let id = selected().part(in: category).id
        return AlloyCatalog.options(in: category).firstIndex { $0.id == id } ?? 0
    }

    private func budgetAndFocus() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    FoundryMetric(title: "Parts invoice", value: FoundryInk.money(bench.total(selected())))
                    FoundryMetric(title: "Budget", value: FoundryInk.money(work.budget))
                    Button { sheet = .budget } label: { Image(systemName: "slider.horizontal.3").frame(width: 40, height: 40) }
                        .accessibilityLabel("Edit budget").disabled(searching)
                }
                Divider()
                focusPicker()
                FoundryEquipment.lowerCaption(work.focus.describes())
                searchAction()
                if !suggested.isEmpty { FoundryEquipment.lowerCaption(suggested) }
            }
        }
    }

    private func focusPicker() -> some View {
        Picker("Engineering focus", selection: $work.focus) {
            ForEach(PrismFocus.allCases.filter { $0 != .client || bench.order != nil }) { focus in
                Text(focus.rawValue).tag(focus)
            }
        }.pickerStyle(.menu).disabled(searching)
    }

    private func searchAction() -> some View {
        Button {
            if searching { searching = false; suggested = "Search canceled." }
            else { suggested = ""; searching = true }
        } label: {
            FoundryActionLabel(name: searching ? "Cancel search" : "Suggest build", symbol: searching ? "xmark" : "slider.horizontal.3")
        }.buttonStyle(.plain)
    }

    private func solve() async {
        let request = work.searchRequest(bench)
        let result = await PrismSearch.suggest(request)
        guard !Task.isCancelled, searching else { return }
        if let result {
            work.write(result, to: work.active)
            suggested = "Suggestion ready. Review the parts and invoice before fitting."
        } else { suggested = "The locked parts alone exceed the available budget." }
        searching = false
    }

    private func briefCard() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundrySectionHead(name: "Engineering brief", detail: work.activeBrief()?.series.rawValue ?? "")
                if let brief = work.activeBrief() {
                    Text(brief.title).font(FoundryInk.body(16, .semibold))
                    FoundryEquipment.lowerCaption(brief.story)
                    inspectionRows(brief)
                }
                Button { sheet = .briefs } label: {
                    FoundryActionLabel(name: work.briefID == nil ? "Choose a brief" : "Change brief", symbol: "list.clipboard", prominent: false)
                }.buttonStyle(.plain).disabled(searching)
            }
        }
    }

    private func inspectionRows(_ brief: PrismBrief) -> some View {
        let readings = brief.inspect(PrismInspection(selected(), on: bench))
        return VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(readings.enumerated()), id: \.offset) { _, reading in
                PrismRuleLine(reading: reading)
            }
        }
    }

    private func manifest() -> some View {
        VStack(spacing: 9) {
            FoundrySectionHead(name: "Parts manifest", detail: "\(work.locks.count) locked")
            FoundryBlock {
                VStack(spacing: 0) {
                    ForEach(AlloyCategory.allCases) { category in
                        componentRow(category)
                        if category != .paint { Divider() }
                    }
                }
            }
        }.disabled(searching)
    }

    private func componentRow(_ category: AlloyCategory) -> some View {
        let part = selected().part(in: category)
        return HStack(spacing: 8) {
            Button { sheet = .parts(category) } label: {
                HStack(spacing: 9) {
                    Image(systemName: FoundryEquipment.symbol(category)).frame(width: 22)
                    VStack(alignment: .leading, spacing: 3) {
                        FoundryKicker(category.title)
                        Text(part.name).font(FoundryInk.body(14, .semibold))
                    }
                    Spacer()
                    Text(FoundryInk.money(bench.quote(part))).font(FoundryInk.mono(10))
                }.contentShape(Rectangle()).frame(minHeight: 49)
            }.buttonStyle(.plain)
            lockAction(category)
        }
    }

    private func lockAction(_ category: AlloyCategory) -> some View {
        let locked = work.locks.contains(category)
        return Button { work.toggleLock(category) } label: {
            Image(systemName: locked ? "lock.fill" : "lock.open")
                .foregroundStyle(locked ? FoundryInk.copper : FoundryInk.secondary)
                .frame(width: 40, height: 44)
        }.buttonStyle(.plain).accessibilityLabel((locked ? "Unlock " : "Lock ") + category.title + " for suggestions")
    }

    private func toolsPanel() -> some View {
        VStack(spacing: 8) {
            studioButton("Compare builds A and B", "arrow.left.arrow.right", .compare)
            studioButton("Run budget trials", "chart.line.uptrend.xyaxis", .trials)
            studioButton("Explore part trade-offs", "chart.dots.scatter", .trade)
            studioButton("Engineering report", "chart.xyaxis.line", .analysis)
            studioButton("Save or open blueprint", "books.vertical", .library)
        }.disabled(searching)
    }

    private func studioButton(_ name: String, _ symbol: String, _ destination: PrismSheet) -> some View {
        Button { sheet = destination } label: { FoundryActionLabel(name: name, symbol: symbol, prominent: false) }
            .buttonStyle(.plain)
    }

    private func installAction() -> some View {
        Button { sheet = .fit } label: {
            FoundryActionLabel(name: "Review installation", symbol: "wrench.and.screwdriver")
        }.buttonStyle(.plain).disabled(searching)
    }

    @ViewBuilder private func presented(_ item: PrismSheet) -> some View {
        switch item {
        case let .parts(category):
            PrismPartBrowser(query: .init(draft: selected(), bench: bench, category: category, focus: work.focus, budget: work.budget)) { part in
                work.write(selected().replacing(part), to: work.active); suggested = ""
            }
        case .briefs:
            PrismBriefBrowser(library: library, current: work.briefID) { selection in
                if let selection { work.chooseBrief(selection, funds: bench.funds) } else { work.briefID = nil }
                suggested = ""
            }
        case .library:
            PrismBlueprintBrowser(library: library, bench: bench, draft: selected()) { plan in
                work.write(plan.draft, to: work.active); suggested = "Opened " + plan.name + "."
            }
        case .budget:
            PrismBudgetEditor(budget: work.budget, bench: bench, draft: selected()) { value in work.budget = value; suggested = "" }
        case .compare:
            PrismCompareScreen(comparison: .init(a: work.a, b: work.b, bench: bench), slot: work.active) {
                work.copyActive()
            }
        case .analysis:
            PrismReportScreen(draft: selected(), bench: bench, focus: work.focus, races: garage.availableRaces, shows: garage.availableShows)
        case .trials:
            PrismBudgetLab(request: work.searchRequest(bench)) { draft, limit in
                work.write(draft, to: work.active); work.budget = limit; suggested = ""
            }
        case .trade:
            PrismTradeDesk(draft: selected(), bench: bench, focus: work.focus, budget: work.budget) { part in
                work.write(selected().replacing(part), to: work.active); suggested = ""
            }
        case .fit:
            PrismFitReview(draft: selected(), bench: bench, budget: work.budget, brief: work.activeBrief(), fit: commit)
        }
    }

    private func commit() -> AlloyAction {
        let draft = selected()
        let result = garage.fitBlueprint(draft.choices, projectID: bench.project.id, budget: work.budget)
        guard result.success else { return result }
        CamberFeedback.success()
        guard let brief = work.activeBrief(), !library.certified(brief),
              brief.certified(PrismInspection(draft, on: bench)) else { return result }
        let awarded = garage.claimWorkshopMilestone(brief.milestoneID(), title: brief.title,
                                                   credits: brief.award(), reputation: brief.reputation())
        library.stamp(brief)
        let suffix = awarded ? " Award: \(brief.award()) credits and \(brief.reputation()) reputation." : ""
        return .complete(result.message + " Brief certified." + suffix)
    }
}

struct PrismRuleLine: View {
    let reading: PrismReading
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Image(systemName: reading.met ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(reading.met ? FoundryInk.green : FoundryInk.secondary)
            Text(reading.name).font(FoundryInk.body(12))
            Spacer()
            Text(reading.target == "Required" ? reading.current : "\(reading.current) / \(reading.target)")
                .font(FoundryInk.mono(10)).multilineTextAlignment(.trailing)
        }.accessibilityElement(children: .combine)
    }
}

struct PrismModal<Content: View>: View {
    let eyebrow: String, title: String
    @ViewBuilder let content: () -> Content
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            FoundryPageFrame(eyebrow, title, content: content)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }.presentationDragIndicator(.visible)
    }
}

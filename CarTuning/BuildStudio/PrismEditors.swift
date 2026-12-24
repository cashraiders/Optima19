import SwiftUI

struct PrismPartBrowser: View {
    let query: PrismShopQuery
    let choose: (AlloyPart) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var ownedOnly = false
    @State private var withinBudget = false
    @State private var sort = PrismPartOrder.price

    var body: some View {
        PrismModal(eyebrow: "Manual specification", title: query.category.title) {
            filterBox()
            partList()
        }
    }

    private func filterBox() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                TextField("Search parts", text: $search).textFieldStyle(.roundedBorder)
                Picker("Sort parts", selection: $sort) {
                    ForEach(PrismPartOrder.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                Toggle("Owned or factory", isOn: $ownedOnly)
                Toggle("Fits build budget", isOn: $withinBudget)
            }.font(FoundryInk.body(14))
        }
    }

    private func results() -> [AlloyPart] {
        query.results(search: search, ownedOnly: ownedOnly, withinBudget: withinBudget, sort: sort)
    }

    private func partList() -> some View {
        let options = results()
        return LazyVStack(alignment: .leading, spacing: 9) {
            FoundrySectionHead(name: "Parts shelf", detail: "\(options.count) options")
            if options.isEmpty { FoundryEquipment.lowerCaption("No parts match the current filters.") }
            ForEach(options) { part in partCard(part) }
        }
    }

    private func partCard(_ part: AlloyPart) -> some View {
        Button {
            choose(part)
            dismiss()
        } label: {
            FoundryBlock(inset: 13) {
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        if let hex = part.paintHex { colorChip(hex) }
                        Text(part.name).font(FoundryInk.title(22))
                        Spacer()
                        if part.id == query.draft.part(in: query.category).id { Image(systemName: "checkmark.circle.fill") }
                    }
                    FoundryEquipment.lowerCaption(part.detail)
                    componentData(part)
                }
            }
        }.buttonStyle(.plain)
    }

    private func colorChip(_ hex: String) -> some View {
        Circle().fill(FoundryInk.paint(hex)).frame(width: 19, height: 19).overlay { Circle().stroke(.black.opacity(0.15)) }
    }

    private func componentData(_ part: AlloyPart) -> some View {
        let gain = query.ratingGain(part)
        return HStack {
            FoundryMetric(title: "Price", value: FoundryInk.money(query.bench.quote(part)))
            FoundryMetric(title: query.category.metric + " delta", value: PrismNotation.signed(gain))
            FoundryMetric(title: "Build invoice", value: FoundryInk.money(query.finalInvoice(part)))
        }
    }
}

struct PrismBriefBrowser: View {
    @ObservedObject var library: PrismLibrary
    let current: String?
    let choose: (PrismBrief?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var series: PrismSeries?
    @State private var openOnly = false
    @State private var search = ""

    var body: some View {
        PrismModal(eyebrow: "Workshop certification", title: "Engineering briefs") {
            browseFilters()
            if current != nil { leaveAction() }
            briefList()
        }
    }

    private func browseFilters() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                TextField("Find a brief", text: $search).textFieldStyle(.roundedBorder)
                Picker("Discipline", selection: $series) {
                    Text("All disciplines").tag(PrismSeries?.none)
                    ForEach(PrismSeries.allCases) { value in Text(value.rawValue).tag(Optional(value)) }
                }
                Toggle("Unfinished only", isOn: $openOnly)
                if let series {
                    let total = PrismBriefBook.all.filter { $0.series == series }.count
                    FoundryEquipment.lowerCaption("\(library.count(in: series)) of \(total) certificates earned.")
                }
            }.font(FoundryInk.body(14))
        }
    }

    private func leaveAction() -> some View {
        Button { choose(nil); dismiss() } label: {
            FoundryActionLabel(name: "Switch to free build", symbol: "square.and.pencil", prominent: false)
        }.buttonStyle(.plain)
    }

    private func filtered() -> [PrismBrief] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return PrismBriefBook.all.filter {
            (series == nil || $0.series == series) && (!openOnly || !library.certified($0))
                && (term.isEmpty || $0.title.localizedCaseInsensitiveContains(term) || $0.story.localizedCaseInsensitiveContains(term))
        }
    }

    private func briefList() -> some View {
        let options = filtered()
        return LazyVStack(spacing: 9) {
            FoundrySectionHead(name: "Brief book", detail: "\(options.count) entries")
            if options.isEmpty { FoundryEquipment.lowerCaption("No briefs match the current filters.") }
            ForEach(options) { brief in briefCard(brief) }
        }
    }

    private func briefCard(_ brief: PrismBrief) -> some View {
        Button { choose(brief); dismiss() } label: {
            FoundryBlock {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        FoundryKicker(brief.series.rawValue)
                        Spacer()
                        if library.certified(brief) { FoundryTag(text: "Certified") }
                        else if current == brief.id { FoundryTag(text: "Active") }
                    }
                    Text(brief.title).font(FoundryInk.title(26))
                    FoundryEquipment.lowerCaption(brief.story)
                    FoundryFactLine(label: "Parts class limit", value: FoundryInk.money(brief.cap))
                    FoundryFactLine(label: "First certificate", value: FoundryInk.money(brief.award()) + " · \(brief.reputation()) REP")
                }
            }
        }.buttonStyle(.plain)
    }
}

struct PrismBudgetEditor: View {
    let bench: PrismBench
    let draft: PrismDraft
    let apply: (Int) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var value: String

    init(budget: Int, bench: PrismBench, draft: PrismDraft, apply: @escaping (Int) -> Void) {
        self.bench = bench; self.draft = draft; self.apply = apply
        _value = State(initialValue: String(budget))
    }

    var body: some View {
        PrismModal(eyebrow: "Purchasing limit", title: "Build budget") {
            input()
            shortcuts()
            balanceCard()
            applyAction()
        }
    }

    private func entered() -> Int? {
        let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, text.allSatisfy(\.isNumber), let amount = Int(text), amount >= 0 else { return nil }
        return amount
    }

    private func input() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 8) {
                FoundryKicker("Maximum invoice in credits")
                TextField("Budget", text: $value).keyboardType(.numberPad).font(FoundryInk.title(34))
            }
        }
    }

    private func shortcuts() -> some View {
        HStack {
            budgetChoice("Invoice", bench.total(draft))
            budgetChoice("Half balance", bench.funds / 2)
            budgetChoice("Balance", bench.funds)
        }
    }

    private func budgetChoice(_ text: String, _ amount: Int) -> some View {
        Button { value = String(amount) } label: { FoundryPanelChoice(name: text, selected: entered() == amount) }
            .buttonStyle(.plain)
    }

    private func balanceCard() -> some View {
        FoundryBlock {
            VStack(spacing: 9) {
                FoundryFactLine(label: "Workshop balance", value: FoundryInk.money(bench.funds))
                FoundryFactLine(label: "Current invoice", value: FoundryInk.money(bench.total(draft)))
                if let entered = entered() {
                    let available = bench.remaining(draft, limit: entered)
                    FoundryFactLine(label: available < 0 ? "Shortfall" : "Available after fit", value: FoundryInk.money(abs(available)))
                    if entered > bench.funds { FoundryEquipment.lowerCaption("Suggestions use the credits currently in the workshop account.") }
                }
            }
        }
    }

    private func applyAction() -> some View {
        Button {
            guard let entered = entered() else { return }
            apply(entered); dismiss()
        } label: { FoundryActionLabel(name: "Set budget", symbol: "checkmark") }
            .buttonStyle(.plain).disabled(entered() == nil)
    }
}

struct PrismBlueprintBrowser: View {
    @ObservedObject var library: PrismLibrary
    let bench: PrismBench
    let draft: PrismDraft
    let restore: (PrismBlueprint) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var search = ""
    @State private var deleting: PrismBlueprint?
    @State private var receipt: FoundryReceipt?

    var body: some View {
        PrismModal(eyebrow: "Personal reference", title: "Blueprint library") {
            saveForm()
            searchField()
            savedList()
        }
        .foundryReceipt($receipt)
        .confirmationDialog("Delete saved blueprint?", isPresented: deleteBinding(), titleVisibility: .visible) {
            Button("Delete blueprint", role: .destructive, action: deleteSelected)
            Button("Keep blueprint", role: .cancel) {}
        }
    }

    private func saveForm() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                FoundrySectionHead(name: "Save this setup")
                TextField("Blueprint name", text: $name).textFieldStyle(.roundedBorder).submitLabel(.done)
                Button(action: save) { FoundryActionLabel(name: "Save blueprint", symbol: "square.and.arrow.down") }
                    .buttonStyle(.plain)
            }
        }
    }

    private func save() {
        let result = library.save(name, draft: draft, chassis: bench.chassis)
        if result.success { name = ""; CamberFeedback.success() }
        receipt = FoundryReceipt(result, success: "Blueprint saved")
    }

    private func searchField() -> some View {
        TextField("Search by name or chassis", text: $search).textFieldStyle(.roundedBorder)
    }

    private func savedList() -> some View {
        let plans = library.book(matching: search)
        return LazyVStack(spacing: 9) {
            FoundrySectionHead(name: "Saved setups", detail: "\(plans.count)")
            if plans.isEmpty { FoundryEquipment.lowerCaption(search.isEmpty ? "Save a setup above to start your library." : "No blueprints match this search.") }
            ForEach(plans) { plan in savedCard(plan) }
        }
    }

    private func savedCard(_ plan: PrismBlueprint) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    FoundryKicker(plan.modelName())
                    Spacer()
                    Button { deleting = plan } label: { Image(systemName: "trash").frame(width: 40, height: 40) }
                        .accessibilityLabel("Delete " + plan.name)
                }
                Text(plan.name).font(FoundryInk.title(25))
                FoundryFactLine(label: "Invoice on this car", value: FoundryInk.money(bench.total(plan.draft)))
                Button { restore(plan); dismiss() } label: {
                    FoundryActionLabel(name: "Open in current slot", symbol: "arrow.down.to.line", prominent: false)
                }.buttonStyle(.plain)
            }
        }
    }

    private func deleteBinding() -> Binding<Bool> {
        Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })
    }

    private func deleteSelected() {
        if let plan = deleting { library.remove(plan) }
        deleting = nil
    }
}

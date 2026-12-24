import SwiftUI

enum CamberAwardFilter: String, CaseIterable {
    case ongoing = "In progress"
    case ready = "Ready"
    case awarded = "Awarded"
    case all = "All"

    func includes(_ report: CamberObjectiveReport) -> Bool {
        switch self {
        case .ongoing: !report.claimed && !report.ready
        case .ready: report.ready
        case .awarded: report.claimed
        case .all: true
        }
    }
}

struct CamberAwardsScreen: View {
    @EnvironmentObject private var garage: AlloyGarageStore
    @State private var filter = CamberAwardFilter.all
    @State private var division: CamberCareerDivision?
    @State private var query = ""

    var body: some View {
        let evidence = CamberCareerEvidence(garage.careerLedger)
        let reports = CamberObjectiveBook.all.map { $0.report(in: evidence) }
        FoundryPageFrame("Career office", "Career objectives") {
            overview(reports)
            filterBar()
            queryField()
            objectiveList(filtered(reports))
        }
    }

    private func overview(_ reports: [CamberObjectiveReport]) -> some View {
        FoundryBlock {
            HStack {
                FoundryMetric(title: "Awarded", value: String(reports.filter(\.claimed).count))
                FoundryMetric(title: "Ready", value: String(reports.filter(\.ready).count))
                FoundryMetric(title: "Objectives", value: String(reports.count))
            }
        }
    }

    private func filterBar() -> some View {
        VStack(alignment: .leading, spacing: 9) {
            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    ForEach(CamberAwardFilter.allCases, id: \.self) { item in
                        Button { filter = item } label: { FoundryPanelChoice(name: item.rawValue, selected: item == filter) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(item == filter ? .isSelected : [])
                    }
                }
            }.scrollIndicators(.hidden)
            Menu {
                Button("All disciplines") { division = nil }
                ForEach(CamberCareerDivision.allCases) { group in
                    Button(group.rawValue) { division = group }
                }
            } label: {
                Label(division?.rawValue ?? "All disciplines", systemImage: "line.3.horizontal.decrease.circle")
                    .font(.subheadline.weight(.semibold)).padding(.vertical, 7)
            }
        }
    }

    private func queryField() -> some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass").foregroundStyle(FoundryInk.secondary)
            TextField("Find an objective", text: $query).submitLabel(.search)
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill") }.accessibilityLabel("Clear search")
            }
        }.padding(12).background(FoundryInk.paper, in: RoundedRectangle(cornerRadius: 12))
    }

    private func filtered(_ reports: [CamberObjectiveReport]) -> [CamberObjectiveReport] {
        let search = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return reports.filter { report in
            filter.includes(report) && (division == nil || report.objective.division == division) && report.objective.matches(search)
        }.sorted { lhs, rhs in
            let l = priority(lhs), r = priority(rhs)
            if l != r { return l < r }
            if lhs.objective.tier != rhs.objective.tier { return lhs.objective.tier < rhs.objective.tier }
            return lhs.objective.name < rhs.objective.name
        }
    }

    private func priority(_ report: CamberObjectiveReport) -> Int {
        if garage.careerBook.pinned == report.id { return 0 }
        if report.ready { return 1 }
        return report.claimed ? 3 : 2
    }

    private func objectiveList(_ reports: [CamberObjectiveReport]) -> some View {
        LazyVStack(alignment: .leading, spacing: 8) {
            FoundrySectionHead(name: division?.rawValue ?? "Objective board", detail: "\(reports.count) listed")
            if reports.isEmpty {
                FoundryBlock { FoundryEquipment.lowerCaption("No objectives match these filters.") }
            }
            ForEach(reports) { report in
                NavigationLink {
                    CamberAwardDetail(objective: report.objective)
                } label: {
                    FoundryBlock { CamberObjectiveRow(report: report) }
                }.buttonStyle(.plain)
                .accessibilityIdentifier("career.goal." + report.id)
            }
        }
    }
}

struct CamberObjectiveRow: View {
    let report: CamberObjectiveReport

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                Image(systemName: report.claimed ? "checkmark.seal.fill" : report.objective.division.symbol)
                    .foregroundStyle(FoundryInk.copper)
                FoundryKicker(report.objective.division.rawValue)
                Spacer()
                Text(report.status).font(.caption.weight(.medium))
            }
            HStack {
                Text(report.objective.name).font(FoundryInk.title(25))
                Spacer()
                Image(systemName: "chevron.right").font(.caption)
            }
            ProgressView(value: report.fraction).tint(report.claimed ? FoundryInk.green : CamberInk.copper)
                .accessibilityLabel("Objective progress")
        }.accessibilityElement(children: .combine)
    }
}

struct CamberAwardDetail: View {
    @EnvironmentObject private var garage: AlloyGarageStore
    let objective: CamberCareerObjective
    @State private var receipt: FoundryReceipt?

    var body: some View {
        let report = garage.careerReport(for: objective)
        FoundryPageFrame(objective.division.rawValue, objective.name) {
            awardBrief(report)
            requirements(report)
            if report.ready {
                Button(action: collect) { FoundryActionLabel(name: "Collect award", symbol: "checkmark.seal") }
                    .buttonStyle(.plain).accessibilityIdentifier("career.claim")
            }
            if !report.claimed {
                actionLink()
                pinControl()
            }
        }.foundryReceipt($receipt)
    }

    private func awardBrief(_ report: CamberObjectiveReport) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                FoundryTag(text: report.status)
                Text(objective.instruction).font(.body)
                Divider()
                HStack {
                    FoundryMetric(title: "Reward", value: FoundryInk.money(objective.reward))
                    FoundryMetric(title: "Reputation", value: "+\(objective.reputation)")
                }
            }
        }
    }

    private func requirements(_ report: CamberObjectiveReport) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: report.claimed ? "Award criteria" : "Qualification")
            FoundryBlock {
                VStack(alignment: .leading, spacing: 15) {
                    ForEach(report.requirements) { item in
                        VStack(alignment: .leading, spacing: 5) {
                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                Image(systemName: report.claimed || item.passed ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(report.claimed || item.passed ? FoundryInk.green : FoundryInk.secondary)
                                Text(item.title).font(.subheadline)
                                Spacer(minLength: 3)
                            }
                            if report.claimed {
                                Text("Target \(item.target)").font(.caption.monospacedDigit()).foregroundStyle(FoundryInk.secondary)
                            } else {
                                Text("\(item.value) / \(item.target)").font(.caption.monospacedDigit())
                                ProgressView(value: item.fraction).tint(CamberInk.copper)
                            }
                        }
                    }
                }
            }
        }
    }

    private func collect() {
        let outcome = garage.collectCareerAward(objective.id)
        if outcome.success {
            if garage.careerBook.pinned == objective.id { garage.pinCareerObjective(nil) }
            CamberFeedback.success()
        }
        receipt = FoundryReceipt(outcome, success: "Career award")
    }

    private func pinControl() -> some View {
        let pinned = garage.careerBook.pinned == objective.id
        return Button {
            garage.pinCareerObjective(pinned ? nil : objective.id)
            CamberFeedback.tick()
        } label: {
            FoundryActionLabel(name: pinned ? "Unpin objective" : "Pin to career overview", symbol: pinned ? "pin.slash" : "pin", prominent: false)
        }.buttonStyle(.plain)
    }

    private func actionLink() -> some View {
        NavigationLink {
            activity()
        } label: {
            FoundryActionLabel(name: destinationLabel(), symbol: "arrow.right")
        }.buttonStyle(.plain)
    }

    private func destinationLabel() -> String {
        switch objective.division {
        case .collection: "Open project garage"
        case .engineering: "Open build studio"
        case .clients: "Open work orders"
        case .circuits: "Open test track"
        case .competition, .exhibitions: "Open events"
        case .finance: "Open cashbook"
        case .facilities: "Open workshop upgrades"
        }
    }

    @ViewBuilder private func activity() -> some View {
        switch objective.division {
        case .collection: FoundryGameplayPage(destination: .garage)
        case .engineering: CamberProgramDestination.studio.screen()
        case .clients: FoundryGameplayPage(destination: .contracts)
        case .circuits: FoundryGameplayPage(destination: .track)
        case .competition, .exhibitions: FoundryGameplayPage(destination: .events)
        case .finance: CamberCashbookScreen()
        case .facilities: FoundryGameplayPage(destination: .workshop)
        }
    }
}

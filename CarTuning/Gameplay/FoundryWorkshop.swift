import SwiftUI

struct FoundryWorkshopScreen: View {
    @EnvironmentObject private var store: AlloyGarageStore
    @State private var receipt: FoundryReceipt?
    @State private var selectedFacility: AlloyFacility = .lift
    @State private var showingHistory = false
    private let facilities: [AlloyFacility] = [.lift, .supply, .telemetry, .studio]

    var body: some View {
        FoundryPageFrame("Atelier operations", "Workshop") {
            facilityBanner()
            stationPicker()
            stationUpgrades()
            recentHistory()
        }
        .foundryReceipt($receipt)
        .sheet(isPresented: $showingHistory) { FoundryWorkshopLedger() }
    }

    private func facilityBanner() -> some View {
        FoundryBlock(inset: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Color.clear.frame(height: 150)
                    .overlay {
                        GeometryReader { proxy in
                            Image("BayWorkbench").resizable().scaledToFill()
                                .frame(width: proxy.size.width, height: proxy.size.height).clipped()
                        }
                    }
                HStack(spacing: 10) {
                    FoundryMetric(title: "Workshop", value: "LVL \(store.workshopLevel)")
                    FoundryMetric(title: "Balance", value: FoundryInk.money(store.credits))
                    FoundryMetric(title: "Reputation", value: "\(store.reputation)")
                }.padding(16)
            }
        }.clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func stationPicker() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: "Facility upgrades")
            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    ForEach(facilities, id: \.self) { facility in
                        Button {
                            selectedFacility = facility
                        } label: {
                            FoundryPanelChoice(name: name(of: facility), symbol: icon(of: facility), selected: selectedFacility == facility)
                        }.buttonStyle(.plain)
                            .accessibilityAddTraits(facility == selectedFacility ? .isSelected : [])
                    }
                }
            }.scrollIndicators(.hidden)
        }
    }

    private func name(of facility: AlloyFacility) -> String {
        switch facility {
        case .lift: "Garage"
        case .supply: "Supply"
        case .telemetry: "Telemetry"
        case .studio: "Studio"
        }
    }

    private func icon(of facility: AlloyFacility) -> String {
        switch facility {
        case .lift: "car.side"
        case .supply: "shippingbox"
        case .telemetry: "waveform.path.ecg"
        case .studio: "lightbulb"
        }
    }

    private func stationUpgrades() -> some View {
        let upgrades = store.upgrades.filter { $0.facility == selectedFacility }.sorted { $0.level < $1.level }
        return VStack(spacing: 9) {
            ForEach(upgrades) { upgrade in upgradeCard(upgrade, options: upgrades) }
        }
    }

    private func upgradeCard(_ upgrade: AlloyUpgrade, options: [AlloyUpgrade]) -> some View {
        let installed = store.isUpgradeInstalled(upgrade)
        let prerequisite = options.first { $0.level == upgrade.level - 1 }
        let needsPrerequisite = prerequisite.map { !store.isUpgradeInstalled($0) } ?? false
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    FoundryKicker("Tier \(upgrade.level)  /  \(name(of: upgrade.facility))")
                    Spacer()
                    if installed { FoundryTag(text: "Installed") }
                }
                Text(upgrade.name).font(FoundryInk.title(25))
                FoundryEquipment.lowerCaption(upgrade.detail)
                if !installed {
                    if needsPrerequisite, let prerequisite {
                        Label("Requires " + prerequisite.name, systemImage: "lock")
                            .font(FoundryInk.body(13, .medium)).foregroundStyle(FoundryInk.secondary)
                    } else {
                        purchaseButton(upgrade)
                    }
                }
            }
        }
    }

    private func purchaseButton(_ upgrade: AlloyUpgrade) -> some View {
        Button {
            let action = store.buyUpgrade(upgrade)
            if action.success { CamberFeedback.success() }
            receipt = FoundryReceipt(action, success: "Facility upgraded")
        } label: {
            FoundryActionLabel(name: "Upgrade · " + FoundryInk.money(upgrade.price), symbol: "arrow.up.forward")
        }.buttonStyle(.plain)
    }

    private func recentHistory() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: "Workshop log")
            if let entry = store.history.first {
                FoundryBlock { FoundryLogLine(entry: entry) }
                Button { showingHistory = true } label: {
                    FoundryActionLabel(name: "Open full log", symbol: "clock.arrow.circlepath", prominent: false)
                }.buttonStyle(.plain)
            } else {
                FoundryBlock { FoundryEquipment.lowerCaption("Completed work and purchases appear here.") }
            }
        }
    }
}

struct FoundryWorkshopLedger: View {
    @EnvironmentObject private var store: AlloyGarageStore
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var body: some View {
        NavigationStack {
            FoundryPageFrame("Activity history", "Workshop log") {
                searchField()
                historyList()
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }.presentationDragIndicator(.visible)
    }

    private func searchField() -> some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(FoundryInk.secondary)
            TextField("Search activity", text: $query).submitLabel(.search)
        }.padding(12).background(FoundryInk.paper, in: RoundedRectangle(cornerRadius: 12))
    }

    private func filteredHistory() -> [AlloyEntry] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return store.history.filter { term.isEmpty || $0.title.localizedCaseInsensitiveContains(term) || $0.detail.localizedCaseInsensitiveContains(term) }
    }

    private func historyList() -> some View {
        let entries = filteredHistory()
        return LazyVStack(spacing: 8) {
            if entries.isEmpty { FoundryEquipment.lowerCaption("No activity matches this search.") }
            ForEach(entries) { entry in FoundryBlock { FoundryLogLine(entry: entry) } }
        }
    }
}

struct FoundryLogLine: View {
    let entry: AlloyEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            FoundryKicker(entry.date.formatted(.dateTime.month(.abbreviated).day().hour().minute().locale(Locale(identifier: "en_US"))))
            Text(entry.title).font(FoundryInk.body(15, .semibold))
            FoundryEquipment.lowerCaption(entry.detail)
        }
    }
}

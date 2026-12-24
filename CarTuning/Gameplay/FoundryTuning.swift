import SwiftUI

struct FoundryTuneScreen: View {
    @EnvironmentObject private var store: AlloyGarageStore
    @State private var category: AlloyCategory = .engine
    @State private var candidateID: String?
    @State private var editingPart: AlloyPart?
    @State private var receipt: FoundryReceipt?

    var body: some View {
        FoundryPageFrame("Build specification", "Tuning bay") {
            specificationPlate()
            nextStep()
            categoryPicker()
            partsCatalogue()
        }
        .onAppear(perform: openRequestedCategory)
        .onChange(of: store.activeProject.id) { _, _ in
            candidateID = nil
            openRequestedCategory()
        }
        .sheet(item: $editingPart, onDismiss: { candidateID = nil }) { part in
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        specificationPlate()
                        selectionPanel(part)
                    }.padding(16)
                }
                .background(FoundryInk.canvas)
                .foregroundStyle(FoundryInk.ink)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { editingPart = nil } } }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .foundryReceipt($receipt)
        }
    }

    private func openRequestedCategory() {
        if store.activeProject.isClient, let request = store.activeOrder {
            category = request.requiredCategory
        }
    }

    private func nextStep() -> some View {
        VStack(alignment: .leading, spacing: 9) {
            if store.activeProject.isClient {
                FoundryEquipment.lowerCaption(store.orderProgress)
            }
            NavigationLink { FoundryTrackScreen() } label: {
                FoundryActionLabel(name: "Take the car to the track", symbol: "flag.checkered", prominent: false)
            }.buttonStyle(.plain)
        }
    }

    private func selectedPart() -> AlloyPart? {
        store.parts(for: category).first { $0.id == candidateID }
    }

    private func specificationPlate() -> some View {
        let project = store.activeProject
        let part = selectedPart()
        return FoundryBlock(inset: 0) {
            VStack(spacing: 0) {
                tuningDrawing(part)
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(project.name).font(FoundryInk.title(27))
                        Spacer()
                        FoundryKicker(part == nil ? "Current spec" : "Preview")
                    }
                    FoundryEquipment.statRow(part.map { store.previewStats(installing: $0) } ?? store.stats(for: project))
                }.padding(15)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func tuningDrawing(_ part: AlloyPart?) -> some View {
        let project = store.activeProject
        let car = store.car(for: project)
        let swatch = if let part, part.category == .paint {
            part.paintHex ?? car.paintHex
        } else {
            store.paintHex(for: project)
        }
        return FoundryElevation(
            paint: FoundryInk.paint(swatch), bodyStyle: car.bodyStyle,
            wheelVariant: variant(.wheels, candidate: part),
            bodyVariant: variant(.body, candidate: part),
            suspensionVariant: variant(.suspension, candidate: part)
        )
        .frame(height: 154)
        .accessibilityLabel("Side elevation of \(car.name), finish \(swatch)")
    }

    private func variant(_ category: AlloyCategory, candidate: AlloyPart?) -> Int {
        let parts = store.parts(for: category)
        if let candidate, candidate.category == category {
            return parts.firstIndex { $0.id == candidate.id } ?? 0
        }
        return parts.firstIndex { store.isInstalled($0) } ?? 0
    }

    private func categoryPicker() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: "Parts bench", detail: FoundryInk.money(store.credits))
            ScrollView(.horizontal) {
                HStack(spacing: 6) {
                    ForEach(FoundryEquipment.categories, id: \.self) { item in
                        Button {
                            category = item
                            candidateID = nil
                        } label: {
                            FoundryPanelChoice(name: item.title, symbol: FoundryEquipment.symbol(item), selected: item == category)
                        }
                        .buttonStyle(.plain).accessibilityAddTraits(item == category ? .isSelected : [])
                    }
                }
            }.scrollIndicators(.hidden)
        }
    }

    private func selectionPanel(_ part: AlloyPart) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                HStack { FoundryKicker("Part preview", color: FoundryInk.copper); Spacer(); priceBadge(part) }
                Text(part.name).font(FoundryInk.title(25))
                FoundryEquipment.lowerCaption(part.detail)
                let current = store.stats(for: store.activeProject)
                let proposed = store.previewStats(installing: part)
                let changes = changeSummary(from: current, to: proposed)
                if !changes.isEmpty { Text(changes).font(FoundryInk.mono(11)).foregroundStyle(FoundryInk.secondary) }
                if !store.isInstalled(part) {
                    Button {
                        let action = store.install(part)
                        if action.success { CamberFeedback.success(); editingPart = nil }
                        else { receipt = FoundryReceipt(action, success: "Installation complete") }
                    } label: {
                        FoundryActionLabel(name: store.owns(part) ? "Fit owned part" : "Install · " + FoundryInk.money(store.price(for: part)), symbol: "wrench.adjustable")
                    }.buttonStyle(.plain)
                }
            }
        }
    }

    private func changeSummary(from before: AlloyStats, to after: AlloyStats) -> String {
        zip(FoundryEquipment.describe(before), FoundryEquipment.describe(after))
            .compactMap { old, new in
                let difference = new.1 - old.1
                return difference == 0 ? nil : "\(new.0) \(difference > 0 ? "+" : "")\(difference)"
            }.joined(separator: "   ")
    }

    private func partsCatalogue() -> some View {
        LazyVStack(alignment: .leading, spacing: 9) {
            FoundryKicker("Fitted · " + store.installedName(for: category))
            ForEach(store.parts(for: category)) { part in
                Button {
                    candidateID = part.id
                    editingPart = part
                } label: { catalogueRow(part) }
                    .buttonStyle(.plain).accessibilityAddTraits(candidateID == part.id ? .isSelected : [])

            }
        }
    }

    private func catalogueRow(_ part: AlloyPart) -> some View {
        FoundryBlock(inset: 12) {
            HStack(spacing: 11) {
                if let hex = part.paintHex {
                    RoundedRectangle(cornerRadius: 8).fill(FoundryInk.paint(hex))
                        .frame(width: 32, height: 32).overlay { RoundedRectangle(cornerRadius: 8).stroke(.black.opacity(0.13)) }
                } else {
                    FoundryIconTile(symbol: FoundryEquipment.symbol(part.category), dark: candidateID == part.id)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(part.name).font(FoundryInk.body(15, .semibold))
                    Text(part.detail).font(FoundryInk.body(12)).foregroundStyle(FoundryInk.secondary).lineLimit(2)
                }
                Spacer(minLength: 3)
                priceBadge(part)
            }
        }
        .overlay {
            if candidateID == part.id {
                RoundedRectangle(cornerRadius: 16).stroke(FoundryInk.copper, lineWidth: 1.5)
            }
        }
    }

    @ViewBuilder private func priceBadge(_ part: AlloyPart) -> some View {
        if store.isInstalled(part) { FoundryTag(text: "Fitted") }
        else if store.owns(part) { FoundryTag(text: "Owned") }
        else { Text(FoundryInk.money(store.price(for: part))).font(FoundryInk.mono(11)) }
    }
}

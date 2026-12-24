import SwiftUI

struct FoundryGarageScreen: View {
    @EnvironmentObject private var store: AlloyGarageStore
    @State private var creating = false
    @State private var inspecting: AlloyProject?
    @State private var receipt: FoundryReceipt?

    var body: some View {
        FoundryPageFrame("Vehicle collection", "Project garage") {
            activeVehicle()
            ownedVehicles()
            Button { creating = true } label: { FoundryActionLabel(name: "Create a project", symbol: "plus") }
                .buttonStyle(.plain)
        }
        .sheet(isPresented: $creating) { FoundryNewProject() }
        .sheet(item: $inspecting) { project in FoundryBuildRecord(project: project) }
        .foundryReceipt($receipt)
    }

    private func activeVehicle() -> some View {
        FoundryBlock(inset: 0) {
            VStack(alignment: .leading, spacing: 0) {
                heroImage()
                VStack(alignment: .leading, spacing: 12) {
                    vehicleTitle()
                    FoundryEquipment.statRow(store.stats(for: store.activeProject))
                    Button { inspecting = store.activeProject } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "list.bullet.clipboard")
                            Text("Build record")
                            Image(systemName: "chevron.right").font(.caption2)
                        }.font(FoundryInk.body(14, .semibold)).foregroundStyle(FoundryInk.copper)
                            .frame(minHeight: 38)
                    }.buttonStyle(.plain)
                    NavigationLink { FoundryTuneScreen() } label: {
                        FoundryActionLabel(name: "Open tuning bay", symbol: "wrench.and.screwdriver.fill")
                    }.buttonStyle(.plain)
                }.padding(16)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func heroImage() -> some View {
        let car = store.car(for: store.activeProject)
        return Color.clear.frame(height: 185)
            .overlay { CamberProjectArt(project: store.activeProject) }
            .clipped()
            .overlay(alignment: .topLeading) {
                Text("IN THE BAY").font(FoundryInk.mono(10)).tracking(1)
                    .padding(.horizontal, 9).padding(.vertical, 6)
                    .background(FoundryInk.paper.opacity(0.9), in: Capsule())
                    .padding(12)
            }
            .accessibilityLabel(car.name)
    }

    private func vehicleTitle() -> some View {
        let car = store.car(for: store.activeProject)
        return VStack(alignment: .leading, spacing: 2) {
            FoundryKicker("\(car.year.formatted(.number.grouping(.never)))  /  \(car.bodyStyle)")
            Text(store.activeProject.name).font(FoundryInk.title(32))
            if car.name != store.activeProject.name {
                Text(car.name).font(FoundryInk.body(14)).foregroundStyle(FoundryInk.secondary)
            }
        }
    }

    private func ownedVehicles() -> some View {
        VStack(spacing: 10) {
            FoundrySectionHead(name: "Your vehicles", detail: "\(store.personalCount) / \(store.projectCapacity) personal bays")
            FoundryBlock {
                VStack(spacing: 0) {
                    ForEach(Array(store.projects.enumerated()), id: \.element.id) { index, project in
                        if index != 0 { Divider().padding(.vertical, 6) }
                        projectRow(project)
                    }
                }
            }
        }
    }

    private func projectRow(_ project: AlloyProject) -> some View {
        let selected = store.activeProject.id == project.id
        return Button {
            if !selected {
                let action = store.selectProject(project.id)
                if action.success { CamberFeedback.tick() }
                else { receipt = FoundryReceipt(action, success: "Project selected") }
            }
        } label: {
            HStack(spacing: 12) {
                Circle().fill(FoundryInk.paint(store.paintHex(for: project)))
                    .frame(width: 14, height: 14).overlay { Circle().stroke(.black.opacity(0.16)) }
                VStack(alignment: .leading, spacing: 3) {
                    Text(project.name).font(FoundryInk.body(16, .semibold))
                    Text(project.isClient ? "Client vehicle" : store.car(for: project).name)
                        .font(FoundryInk.body(13)).foregroundStyle(FoundryInk.secondary)
                }
                Spacer()
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(selected ? FoundryInk.copper : FoundryInk.secondary)
            }
            .padding(.vertical, 5).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct FoundryNewProject: View {
    @EnvironmentObject private var store: AlloyGarageStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var query = ""
    @State private var selection: String?
    @State private var receipt: FoundryReceipt?

    var body: some View {
        NavigationStack {
            FoundryPageFrame("Project intake", "New build") {
                nameField()
                catalogueHeader()
                catalogue()
            }
            .safeAreaInset(edge: .bottom) {
                createButton().padding(.horizontal, 20).padding(.vertical, 8).background(.ultraThinMaterial)
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }
        .foundryReceipt($receipt)
        .presentationDragIndicator(.visible)
    }

    private func nameField() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 8) {
                FoundryKicker("Project name")
                TextField("Name this build", text: $name)
                    .font(FoundryInk.body(17, .medium))
                    .textInputAutocapitalization(.words).submitLabel(.done)
                    .onChange(of: name) { _, value in
                        if value.count > 40 { name = String(value.prefix(40)) }
                    }
            }
        }
    }

    private func catalogueHeader() -> some View {
        VStack(spacing: 10) {
            FoundrySectionHead(name: "Choose a chassis", detail: FoundryInk.money(store.credits))
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(FoundryInk.secondary)
                TextField("Search chassis", text: $query).submitLabel(.search)
            }
            .font(FoundryInk.body(15)).padding(12)
            .background(FoundryInk.paper, in: RoundedRectangle(cornerRadius: 10))
        }
    }

    private func filteredCars() -> [AlloyCar] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return store.availableCars.filter { term.isEmpty || $0.name.localizedCaseInsensitiveContains(term) || $0.bodyStyle.localizedCaseInsensitiveContains(term) }
    }

    private func selectedCar() -> AlloyCar? {
        store.availableCars.first { $0.id == selection }
    }

    private func catalogue() -> some View {
        LazyVStack(spacing: 8) {
            let cars = filteredCars()
            if cars.isEmpty { FoundryEquipment.lowerCaption("No chassis match this search.") }
            ForEach(cars) { car in carRow(car) }
        }
    }

    private func carRow(_ car: AlloyCar) -> some View {
        Button {
            selection = car.id
        } label: {
            FoundryBlock(inset: 13) {
                HStack(spacing: 10) {
                    Image(systemName: selection == car.id ? "largecircle.fill.circle" : "circle")
                        .foregroundStyle(selection == car.id ? FoundryInk.copper : FoundryInk.secondary)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(car.name).font(FoundryInk.body(16, .semibold))
                        Text("\(String(car.year)) · \(car.bodyStyle)").font(FoundryInk.body(12))
                            .foregroundStyle(FoundryInk.secondary)
                    }
                    Spacer()
                    Text(FoundryInk.money(car.price)).font(FoundryInk.mono(12))
                }
            }
        }.buttonStyle(.plain).accessibilityAddTraits(selection == car.id ? .isSelected : [])
    }

    private func createButton() -> some View {
        Button {
            guard let car = selectedCar() else { return }
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            let result = store.createProject(named: trimmed.isEmpty ? car.name : trimmed, car: car)
            if result.success { dismiss() } else { receipt = FoundryReceipt(result, success: "Project created") }
        } label: {
            FoundryActionLabel(name: selectedCar().map { "Build \($0.name) · \(FoundryInk.money($0.price))" } ?? "Choose a chassis", symbol: "plus")
        }
        .buttonStyle(.plain).disabled(selection == nil).opacity(selection == nil ? 0.55 : 1)
    }
}

struct FoundryOrderScreen: View {
    @EnvironmentObject private var store: AlloyGarageStore
    @State private var receipt: FoundryReceipt?

    var body: some View {
        FoundryPageFrame("Client services", "Work orders") {
            if let order = store.activeOrder { activeOrder(order) }
            orderBoard()
        }
        .foundryReceipt($receipt)
    }

    private func activeOrder(_ order: AlloyOrder) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: "On the lift", detail: "Active order")
            FoundryBlock {
                VStack(alignment: .leading, spacing: 14) {
                    clientTitle(order, active: true)
                    FoundryEquipment.lowerCaption(order.detail)
                    orderFacts(order)
                    Divider()
                    Text(store.orderProgress).font(FoundryInk.body(14, .medium)).fixedSize(horizontal: false, vertical: true)
                    activeActions()
                }
            }
        }
    }

    @ViewBuilder private func activeActions() -> some View {
        if store.canDeliver {
            Button {
                receipt = FoundryReceipt(store.deliverOrder(), success: "Vehicle delivered")
            } label: { FoundryActionLabel(name: "Deliver to client", symbol: "checkmark") }
                .buttonStyle(.plain)
        } else {
            if let clientProject = store.projects.first(where: { $0.isClient }), store.activeProject.id != clientProject.id {
                Button {
                    receipt = FoundryReceipt(store.selectProject(clientProject.id), success: "Client vehicle selected")
                } label: { FoundryActionLabel(name: "Move client car into bay", symbol: "car.side") }
                    .buttonStyle(.plain)
            } else {
                NavigationLink { FoundryTuneScreen() } label: { FoundryActionLabel(name: "Tune client vehicle") }
                    .buttonStyle(.plain)
                NavigationLink { FoundryTrackScreen() } label: {
                    FoundryActionLabel(name: "Run a track test", symbol: "flag.checkered", prominent: false)
                }.buttonStyle(.plain)
            }
        }
    }

    private func orderBoard() -> some View {
        VStack(spacing: 10) {
            FoundrySectionHead(name: "Order book", detail: "\(store.availableOrders.count) briefs")
            ForEach(store.availableOrders) { order in orderCard(order) }
        }
    }

    private func orderCard(_ order: AlloyOrder) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                clientTitle(order, active: false)
                FoundryEquipment.lowerCaption(order.detail)
                orderFacts(order)
                if store.activeOrder == nil {
                    Button {
                        receipt = FoundryReceipt(store.acceptOrder(order), success: "Vehicle received")
                    } label: { FoundryActionLabel(name: "Accept work order", symbol: "arrow.down.left", prominent: false) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private func clientTitle(_ order: AlloyOrder, active: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            FoundryIconTile(symbol: FoundryEquipment.symbol(order.requiredCategory), dark: active)
            VStack(alignment: .leading, spacing: 3) {
                FoundryKicker(order.client)
                Text(order.name).font(FoundryInk.title(24))
            }
            Spacer(minLength: 0)
        }
    }

    private func orderFacts(_ order: AlloyOrder) -> some View {
        VStack(spacing: 7) {
            if let model = store.availableCars.first(where: { $0.id == order.carID }) {
                FoundryFactLine(label: "Vehicle", value: model.name)
            }
            FoundryFactLine(label: "Requested work", value: order.requiredCategory.title)
            FoundryFactLine(label: "Target", value: order.requiredCategory.measurement(order.target))
            FoundryFactLine(label: "Payout", value: FoundryInk.money(order.reward))
        }
    }
}

struct FoundryBuildRecord: View {
    let project: AlloyProject
    @EnvironmentObject private var store: AlloyGarageStore
    @Environment(\.dismiss) private var dismiss
    @State private var confirmSale = false
    @State private var receipt: FoundryReceipt?

    var body: some View {
        NavigationStack {
            FoundryPageFrame("Build record", project.name) {
                identification()
                fittedComponents()
                lapHistory()
                if canSell() { appraisal() }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }
        .presentationDragIndicator(.visible)
        .confirmationDialog("Sell " + project.name + "?", isPresented: $confirmSale, titleVisibility: .visible) {
            Button("Sell for " + resalePrice(), role: .destructive, action: completeSale)
            Button("Keep project", role: .cancel) {}
        } message: {
            Text("The car and its parts will leave your collection.")
        }
        .foundryReceipt($receipt)
    }

    private func identification() -> some View {
        let car = store.car(for: project)
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    FoundryKicker(car.bodyStyle + "  /  " + String(car.year))
                    Spacer()
                    FoundryTag(text: project.isClient ? "Client vehicle" : "Personal build")
                }
                FoundryFactLine(label: "Chassis", value: car.name)
                FoundryFactLine(label: "Current setup", value: project.tested ? "Track tested" : "Awaiting test")
                FoundryEquipment.statRow(store.stats(for: project))
            }
        }
    }

    private func fittedComponents() -> some View {
        VStack(spacing: 10) {
            FoundrySectionHead(name: "Fitted components")
            FoundryBlock {
                VStack(spacing: 10) {
                    ForEach(FoundryEquipment.categories, id: \.self) { category in
                        FoundryFactLine(label: category.title, value: fittedPart(category))
                    }
                }
            }
        }
    }

    private func fittedPart(_ category: AlloyCategory) -> String {
        if let identifier = project.installedID(for: category),
           let part = store.parts(for: category).first(where: { $0.id == identifier }) {
            return part.name
        }
        return "Factory"
    }

    private func lapHistory() -> some View {
        let circuits = store.circuits.filter { project.bestLap[$0.id] != nil }
        return VStack(spacing: 10) {
            FoundrySectionHead(name: "Personal bests", detail: "\(circuits.count) circuits")
            FoundryBlock {
                if circuits.isEmpty {
                    FoundryEquipment.lowerCaption("Complete a test lap to record your first time.")
                } else {
                    VStack(spacing: 10) {
                        ForEach(circuits) { circuit in
                            if let lap = project.bestLap[circuit.id] {
                                FoundryFactLine(label: circuit.name, value: FoundryInk.seconds(lap))
                            }
                        }
                    }
                }
            }
        }
    }

    private func canSell() -> Bool {
        !project.isClient && store.personalCount > 1
    }

    private func resalePrice() -> String {
        FoundryInk.money(store.resaleValue(for: project))
    }

    private func appraisal() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                FoundrySectionHead(name: "Project appraisal")
                FoundryEquipment.lowerCaption("The offer includes the chassis and every part purchased for this build.")
                Button { confirmSale = true } label: {
                    FoundryActionLabel(name: "Sell project · " + resalePrice(), symbol: "banknote", prominent: false)
                }.buttonStyle(.plain)
            }
        }
    }

    private func completeSale() {
        let action = store.sellProject(project.id)
        if action.success {
            CamberFeedback.success()
            dismiss()
        } else {
            receipt = FoundryReceipt(action, success: "Project sold")
        }
    }
}

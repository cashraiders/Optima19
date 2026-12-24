import Combine
import Foundation

@MainActor
final class AlloyGarageStore: ObservableObject {
    @Published private var ledger: AlloyLedger
    private let vault: AlloyVault

    init(defaults: UserDefaults = .standard) {
        let vault = AlloyVault(defaults: defaults)
        self.vault = vault
        self.ledger = vault.read()
        vault.write(ledger)
    }

    var credits: Int { ledger.credits }
    var reputation: Int { ledger.reputation }
    var workshopLevel: Int { ledger.upgrades.count + 1 }
    var projects: [AlloyProject] { ledger.projects }
    var activeProject: AlloyProject { ledger.projects.first { $0.id == ledger.selectedID } ?? ledger.projects[0] }
    var activeOrder: AlloyOrder? { ledger.orderID.flatMap { AlloyCatalog.orderIndex[$0] } }
    var clientProject: AlloyProject? { ledger.projects.first(where: \.isClient) }
    var availableCars: [AlloyCar] { AlloyCatalog.cars }
    var availableRaces: [AlloyRace] { AlloyCatalog.races.filter { $0.reputation <= reputation } }
    var availableShows: [AlloyShow] { AlloyCatalog.shows.filter { $0.reputation <= reputation } }
    var circuits: [AlloyCircuit] { AlloyCatalog.circuits }
    var upgrades: [AlloyUpgrade] { AlloyCatalog.upgrades }
    var history: [AlloyEntry] { ledger.history }
    var careerBook: CamberCareerBook { ledger.books }
    var careerLedger: AlloyLedger { ledger }

    var projectCapacity: Int { 3 + ledger.facilityLevel(.lift) * 2 }
    var personalCount: Int { projects.filter { !$0.isClient }.count }

    var availableOrders: [AlloyOrder] {
        Array(AlloyCatalog.orders.lazy.filter { !self.ledger.fulfilled.contains($0.id) && self.ledger.orderID != $0.id }.prefix(8))
    }

    var canDeliver: Bool {
        guard let order = activeOrder, let client = clientProject else { return false }
        return meetsBrief(client, order: order) && client.tested
    }

    var orderProgress: String {
        guard let order = activeOrder, let client = clientProject else { return "Choose a client brief to begin." }
        let metric = order.requiredCategory
        let current = stats(for: client).value(for: metric)
        if client.installedID(for: metric) == nil {
            return "Fit an aftermarket \(metric.title.lowercased()) option. Target \(metric.measurement(order.target))."
        }
        guard current >= order.target else {
            return "\(metric.measurement(current)) / \(metric.measurement(order.target)). A stronger setup is needed."
        }
        return client.tested ? "Specification verified. Ready for handover." : "Target reached. Test this setup on any circuit."
    }

    func car(for project: AlloyProject) -> AlloyCar {
        AlloyCatalog.car(for: project)
    }

    func stats(for project: AlloyProject) -> AlloyStats {
        AlloyCatalog.stats(for: project)
    }

    func paintHex(for project: AlloyProject) -> String {
        project.installedID(for: .paint).flatMap { AlloyCatalog.partIndex[$0]?.paintHex } ?? car(for: project).paintHex
    }

    func parts(for category: AlloyCategory) -> [AlloyPart] {
        AlloyCatalog.options(in: category)
    }

    func isInstalled(_ part: AlloyPart) -> Bool {
        if let installed = activeProject.installedID(for: part.category) { return installed == part.id }
        return isFactory(part)
    }

    func installedName(for category: AlloyCategory) -> String {
        activeProject.installedID(for: category).flatMap { AlloyCatalog.partIndex[$0]?.name } ?? AlloyCatalog.factoryPart(for: category).name
    }

    func owns(_ part: AlloyPart) -> Bool {
        isFactory(part) || activeProject.inventory.contains(part.id)
    }

    func price(for part: AlloyPart) -> Int {
        guard !owns(part) else { return 0 }
        return part.price * (100 - 4 * ledger.facilityLevel(.supply)) / 100
    }

    func previewStats(installing part: AlloyPart) -> AlloyStats {
        var preview = activeProject
        apply(part, to: &preview)
        return stats(for: preview)
    }

    func isUpgradeInstalled(_ upgrade: AlloyUpgrade) -> Bool {
        ledger.upgrades.contains(upgrade.id)
    }

    func canUpgrade(_ upgrade: AlloyUpgrade) -> Bool {
        ledger.facilityLevel(upgrade.facility) + 1 == upgrade.level && credits >= upgrade.price
    }

    func hasWon(_ eventID: String) -> Bool {
        ledger.wins.contains(eventID)
    }

    @discardableResult
    func selectProject(_ id: UUID) -> AlloyAction {
        guard let index = ledger.projectIndex(id) else { return .declined("This project is no longer in the garage.") }
        if ledger.selectedID != id { mutate { $0.selectedID = id } }
        return .complete("\(ledger.projects[index].name) is in the work bay.")
    }

    @discardableResult
    func createProject(named name: String, car selected: AlloyCar) -> AlloyAction {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 40 else { return .declined("Use a project name between 1 and 40 characters.") }
        guard let car = AlloyCatalog.carIndex[selected.id] else { return .declined("This car is unavailable.") }
        guard personalCount < projectCapacity else { return .declined("All project bays are occupied. Expand the workshop to add more.") }
        guard credits >= car.price else { return .declined("You need \(car.price - credits) more credits for this car.") }
        let project = AlloyProject(id: UUID(), name: trimmed, carID: car.id, isClient: false)
        mutate { next in
            next.credits -= car.price
            next.projects.append(project)
            next.selectedID = project.id
            next.books.discover("purchased-models", car.id)
            next.books.post(-car.price, to: .chassis, detail: project.name, balance: next.credits)
            next.record("Project started", "\(trimmed) · \(car.name) · −\(car.price) cr")
        }
        return .complete("\(trimmed) is ready in the work bay.")
    }

    func resaleValue(for project: AlloyProject) -> Int {
        let equipmentValue = project.inventory.compactMap { AlloyCatalog.partIndex[$0]?.price }.reduce(0, +)
        return car(for: project).price * 60 / 100 + equipmentValue / 4
    }

    @discardableResult
    func sellProject(_ id: UUID) -> AlloyAction {
        guard let index = ledger.projectIndex(id) else { return .declined("This project is no longer in the garage.") }
        let project = projects[index]
        guard !project.isClient else { return .declined("Client vehicles must be returned to their owners.") }
        guard personalCount > 1 else { return .declined("Keep one personal car in the garage.") }
        let price = resaleValue(for: project)
        mutate { next in
            next.projects.remove(at: index)
            if next.selectedID == id { next.selectedID = next.projects.first { !$0.isClient }!.id }
            next.credits += price
            next.books.increment("sales")
            next.books.post(price, to: .trade, detail: project.name, balance: next.credits)
            next.record("Project sold", "\(project.name) · +\(price) cr")
        }
        return .complete("\(project.name) sold for \(price) credits.")
    }

    @discardableResult
    func acceptOrder(_ selected: AlloyOrder) -> AlloyAction {
        guard activeOrder == nil else { return .declined("Finish the current client commission first.") }
        guard let order = availableOrders.first(where: { $0.id == selected.id }),
              let car = AlloyCatalog.carIndex[order.carID] else { return .declined("This commission is no longer on the board.") }
        let project = AlloyProject(id: UUID(), name: car.name, carID: car.id, isClient: true)
        mutate { next in
            next.projects.append(project)
            next.selectedID = project.id
            next.orderID = order.id
            next.record("Commission accepted", "\(order.client) · \(car.name) · \(order.name)")
        }
        return .complete("\(order.client)’s \(car.name) is in the work bay.")
    }

    @discardableResult
    func install(_ selected: AlloyPart) -> AlloyAction {
        guard let part = AlloyCatalog.partIndex[selected.id], let index = ledger.projectIndex(ledger.selectedID) else {
            return .declined("This component is unavailable.")
        }
        if isInstalled(part) { return .complete("\(part.name) is already fitted.") }
        let cost = price(for: part)
        guard credits >= cost else { return .declined("You need \(cost - credits) more credits for this component.") }
        mutate { next in
            apply(part, to: &next.projects[index])
            next.credits -= cost
            next.books.fitted(part, project: next.projects[index], cost: cost)
            next.books.post(-cost, to: .parts, detail: part.name, balance: next.credits)
            next.record("Part installed", "\(next.projects[index].name) · \(part.name) · \(cost == 0 ? "Owned" : "−\(cost) cr")")
        }
        return .complete("\(part.name) fitted.")
    }

    @discardableResult
    func deliverOrder() -> AlloyAction {
        guard let order = activeOrder, let client = clientProject else { return .declined("There is no active commission.") }
        guard canDeliver else { return .declined(orderProgress) }
        mutate { next in
            next.award(order.reward, reputation: order.reputation)
            next.books.handedOver(order, project: client)
            next.books.post(order.reward, to: .commissions, detail: order.name, balance: next.credits)
            next.fulfilled.insert(order.id)
            if next.fulfilled.count == AlloyCatalog.orders.count { next.fulfilled.removeAll() }
            next.projects.removeAll { $0.id == client.id }
            if next.selectedID == client.id { next.selectedID = next.projects[0].id }
            next.orderID = nil
            next.record("Client handover", "\(order.client) · \(order.name) · +\(order.reward) cr")
        }
        return .complete("Delivered to \(order.client). Earned \(order.reward) credits and \(order.reputation) reputation.")
    }

    @discardableResult
    func buyUpgrade(_ selected: AlloyUpgrade) -> AlloyAction {
        guard let upgrade = AlloyCatalog.upgradeIndex[selected.id] else { return .declined("This upgrade is unavailable.") }
        guard !isUpgradeInstalled(upgrade) else { return .complete("\(upgrade.name) is already installed.") }
        guard ledger.facilityLevel(upgrade.facility) + 1 == upgrade.level else { return .declined("Install the previous upgrade in this series first.") }
        guard credits >= upgrade.price else { return .declined("You need \(upgrade.price - credits) more credits for this upgrade.") }
        mutate { next in
            next.upgrades.insert(upgrade.id)
            next.books.post(-upgrade.price, to: .facilities, detail: upgrade.name, balance: next.credits)
            next.credits -= upgrade.price
            next.record("Workshop expanded", "\(upgrade.name) · −\(upgrade.price) cr")
        }
        return .complete("\(upgrade.name) is ready. \(upgrade.detail)")
    }

    func runTrack(_ selected: AlloyCircuit, shifts: [Double], race entry: AlloyRace? = nil) -> AlloyRun {
        guard let circuit = AlloyCatalog.circuitIndex[selected.id], let precision = AlloyTelemetry.averageShift(shifts),
              let index = ledger.projectIndex(ledger.selectedID) else { return .unavailable("Complete the timing gates to record a lap.") }
        let race = entry.flatMap { invite in availableRaces.first { $0.id == invite.id && $0.circuitID == circuit.id } }
        guard entry == nil || race != nil else { return .unavailable("Choose an unlocked race on its scheduled circuit.") }
        let project = ledger.projects[index]
        let time = AlloyTelemetry.lapTime(on: circuit, stats: stats(for: project), precision: precision)
        let score = Int((precision * 100).rounded())
        let won = race.map { time <= $0.targetTime } ?? true
        let stipend = 90 + score + 35 * ledger.facilityLevel(.telemetry)
        let winnerBonus = race.flatMap { won ? eventPayout($0.id, purse: $0.reward) : nil } ?? 0
        let earnedRep = race == nil ? 1 : (won ? 4 : 1)
        let reward = stipend + winnerBonus
        let title = race == nil ? "Lap recorded" : (won ? "Race won" : "Race complete")
        let detail = race.map { event in
            let gap = String(format: "%.2f", abs(time - event.targetTime))
            return "\(circuit.name) · \(gap)s \(won ? "under" : "over") the target."
        } ?? "\(circuit.name) · \(score)% shift precision."
        let result = AlloyRun(title: title, detail: detail, time: time, reward: reward, won: won, score: score)
        mutate { next in
            next.projects[index].recordLap(on: circuit, time: time)
            next.award(reward, reputation: earnedRep)
            var notebook = next.lapNotebook ?? CamberLapNotebook()
            notebook.append(CamberLapTrace(run: result, project: project, circuit: circuit, race: race, shifts: shifts))
            next.lapNotebook = notebook
            next.books.finishedLap(circuit, project: project, race: race, result: result)
            next.books.post(reward, to: race == nil ? .testing : .racing, detail: race?.name ?? circuit.name, balance: next.credits)
            if let race, won { next.wins.insert(race.id) }
            next.record(title, "\(project.name) · \(circuit.name) · \(String(format: "%.2f", time))s · +\(reward) cr")
        }
        let car = car(for: project)
        NotificationCenter.default.post(name: .alloyLapRecorded, object: nil, userInfo: [
            "runID": result.id.uuidString, "carID": car.id, "carName": car.name,
            "circuitID": circuit.id, "circuitName": circuit.name, "seconds": time, "score": score
        ])
        return result
    }

    func enterShow(_ selected: AlloyShow) -> AlloyRun {
        guard let show = availableShows.first(where: { $0.id == selected.id }) else { return .unavailable("This exhibition has not unlocked yet.") }
        let project = activeProject
        let score = AlloyTelemetry.showScore(show, project: project, studio: ledger.facilityLevel(.studio))
        let won = score >= show.targetStyle
        let purse = won ? eventPayout(show.id, purse: show.reward) : 0
        let title = won ? "Exhibition winner" : "Exhibition judged"
        let verdict = won && purse == 0 ? "Improve your best score of \(ledger.showBests?[show.id] ?? show.targetStyle) to earn another prize." : "Featured category: \(show.category.title)."
        let detail = "\(score) presentation points against a target of \(show.targetStyle). \(verdict)"
        mutate { next in
            next.books.judged(show, project: project, score: score, won: won)
            if purse > 0 {
                next.award(purse, reputation: next.wins.contains(show.id) ? 1 : 4)
                next.books.post(purse, to: .exhibitions, detail: show.name, balance: next.credits)
                next.wins.insert(show.id)
                var records = next.showBests ?? [:]
                records[show.id] = score
                next.showBests = records
            }
            next.record(title, "\(show.name) · \(score) pts · +\(purse) cr")
        }
        return AlloyRun(title: title, detail: detail, time: 0, reward: purse, won: won, score: score)
    }

    func eventPayout(_ id: String, purse: Int) -> Int {
        guard hasWon(id) else { return purse }
        if let show = AlloyCatalog.showIndex[id] {
            let score = AlloyTelemetry.showScore(show, project: activeProject, studio: ledger.facilityLevel(.studio))
            if score <= (ledger.showBests?[id] ?? show.targetStyle) { return 0 }
        }
        return max(1, purse / 4)
    }

    @discardableResult
    func claimWorkshopMilestone(_ key: String, title: String, credits payout: Int, reputation earned: Int) -> Bool {
        guard !key.isEmpty, !title.isEmpty, payout >= 0, earned >= 0, !ledger.books.claims.contains(key) else { return false }
        mutate { next in
            next.books.claims.insert(key)
            next.award(payout, reputation: earned)
            next.books.post(payout, to: .awards, detail: title, balance: next.credits)
            next.record("Program award", "\(title) · +\(payout) cr · +\(earned) reputation")
        }
        return true
    }

    @discardableResult
    func fitBlueprint(_ choices: [AlloyCategory: String], projectID: UUID, budget: Int) -> AlloyAction {
        guard activeProject.id == projectID, let index = ledger.projectIndex(projectID) else {
            return .declined("Select the project this blueprint was prepared for.")
        }
        guard !choices.isEmpty, budget >= 0 else { return .declined("Choose parts and set a valid budget first.") }
        var fitting: [(part: AlloyPart, cost: Int)] = []
        for category in AlloyCategory.allCases {
            guard let id = choices[category] else { continue }
            guard let part = AlloyCatalog.partIndex[id], part.category == category else {
                return .declined("A selected part is unavailable for its category.")
            }
            if !isInstalled(part) { fitting.append((part, price(for: part))) }
        }
        let total = fitting.reduce(0) { $0 + $1.cost }
        guard total <= budget else { return .declined("The selected parts exceed the build budget.") }
        guard total <= credits else { return .declined("The workshop needs \(total - credits) more credits.") }
        guard !fitting.isEmpty else { return .complete("This specification is already fitted.") }
        mutate { next in
            for item in fitting {
                apply(item.part, to: &next.projects[index])
                next.books.fitted(item.part, project: next.projects[index], cost: item.cost)
            }
            next.credits -= total
            next.books.increment("blueprints")
            next.books.post(-total, to: .parts, detail: "Blueprint · " + next.projects[index].name, balance: next.credits)
            next.record("Blueprint fitted", "\(next.projects[index].name) · \(fitting.count) changes · \(total) cr")
        }
        return .complete("Fitted \(fitting.count) changes for \(total) credits.")
    }

    func pinCareerObjective(_ id: String?) {
        guard ledger.books.pinned != id else { return }
        mutate { $0.books.pinned = id }
    }

    private func isFactory(_ part: AlloyPart) -> Bool {
        part.id == "factory-\(part.category.rawValue)"
    }

    private func apply(_ part: AlloyPart, to project: inout AlloyProject) {
        if isFactory(part) {
            project.installed.removeValue(forKey: part.category.rawValue)
            project.tested = false
        } else {
            project.fit(part)
        }
    }

    private func meetsBrief(_ project: AlloyProject, order: AlloyOrder) -> Bool {
        project.isClient && project.carID == order.carID && project.installedID(for: order.requiredCategory) != nil
            && stats(for: project).value(for: order.requiredCategory) >= order.target
    }

    private func mutate(_ edit: (inout AlloyLedger) -> Void) {
        var next = ledger
        edit(&next)
        vault.write(next)
        ledger = next
    }
}

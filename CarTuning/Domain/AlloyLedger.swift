import Foundation

struct AlloyLedger: Codable {
    var credits: Int
    var reputation: Int
    var projects: [AlloyProject]
    var selectedID: UUID
    var orderID: String?
    var fulfilled: Set<String> = []
    var upgrades: Set<String> = []
    var wins: Set<String> = []
    var showBests: [String: Int]?
    var history: [AlloyEntry] = []
    var lapNotebook: CamberLapNotebook?
    private(set) var careerArchive: CamberCareerBook?

    var books: CamberCareerBook {
        get { careerArchive ?? CamberCareerBook(openingBalance: credits) }
        set { careerArchive = newValue }
    }

    static func newGarage() -> Self {
        let first = AlloyCatalog.cars[0]
        let project = AlloyProject(id: UUID(), name: first.name, carID: first.id, isClient: false)
        return Self(credits: 12_500, reputation: 0, projects: [project], selectedID: project.id, careerArchive: CamberCareerBook(openingBalance: 12_500))
    }

    func projectIndex(_ id: UUID) -> Int? {
        projects.firstIndex { $0.id == id }
    }

    func facilityLevel(_ facility: AlloyFacility) -> Int {
        upgrades.compactMap { AlloyCatalog.upgradeIndex[$0] }.filter { $0.facility == facility }.map(\.level).max() ?? 0
    }

    mutating func record(_ title: String, _ detail: String) {
        history.insert(AlloyEntry(title: title, detail: detail, date: Date()), at: 0)
        if history.count > 180 { history.removeLast(history.count - 180) }
    }

    mutating func award(_ amount: Int, reputation earned: Int) {
        credits += amount
        reputation += earned
    }

    mutating func reconcile() {
        projects.removeAll { AlloyCatalog.carIndex[$0.carID] == nil }
        if !projects.contains(where: { !$0.isClient }) {
            projects.append(contentsOf: Self.newGarage().projects)
        }
        let validOrder = orderID.flatMap { AlloyCatalog.orderIndex[$0] }
        let clientID = projects.first { $0.isClient && $0.carID == validOrder?.carID }?.id
        if clientID == nil { orderID = nil }
        projects.removeAll { $0.isClient && $0.id != clientID }
        if projectIndex(selectedID) == nil { selectedID = projects[0].id }
        for index in projects.indices {
            projects[index].installed = projects[index].installed.filter { key, id in
                AlloyCatalog.partIndex[id]?.category.rawValue == key && !id.hasPrefix("factory-")
            }
            projects[index].inventory.formUnion(projects[index].installed.values)
        }
        credits = max(0, credits)
        reputation = max(0, reputation)
        if careerArchive == nil {
            careerArchive = CamberCareerBook(openingBalance: credits)
        }
    }
}

struct AlloyVault {
    static let key = "alloy.workshop.ledger.v1"
    let defaults: UserDefaults

    func read() -> AlloyLedger {
        guard let data = defaults.data(forKey: Self.key),
              var saved = try? JSONDecoder().decode(AlloyLedger.self, from: data) else { return .newGarage() }
        saved.reconcile()
        return saved
    }

    func write(_ ledger: AlloyLedger) {
        guard let data = try? JSONEncoder().encode(ledger) else { return }
        defaults.set(data, forKey: Self.key)
    }
}

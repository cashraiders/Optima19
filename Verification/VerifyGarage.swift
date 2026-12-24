import Foundation

@main
struct AlloyGarageVerification {
    @MainActor
    static func main() {
        let suite = "alloy.verification.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let garage = AlloyGarageStore(defaults: defaults)
        let starter = garage.activeProject
        precondition(starter.name == "Kestrel RS" && garage.credits == 12_500)
        verifyCatalog()
        verifyTrackPhysics()

        let order = garage.availableOrders[0]
        precondition(garage.acceptOrder(order).success)
        let client = garage.activeProject
        precondition(client.isClient && !garage.canDeliver && !garage.acceptOrder(order).success)
        let engine = garage.parts(for: .engine)[1]
        precondition(garage.previewStats(installing: engine).power == 202)
        precondition(garage.install(engine).success && garage.credits == 11_700)
        precondition(!garage.canDeliver && garage.owns(engine) && garage.price(for: engine) == 0)
        let first = garage.runTrack(garage.circuits[0], shifts: [0.71, 0.87, 0.90])
        precondition(first.won && first.time > 0 && garage.canDeliver)
        precondition(garage.activeProject.bestLap[garage.circuits[0].id] == first.time)
        precondition(garage.install(garage.parts(for: .engine)[0]).success && !garage.canDeliver)
        precondition(garage.install(engine).success && !garage.canDeliver)
        _ = garage.runTrack(garage.circuits[0], shifts: [1, 1, 1])
        precondition(garage.canDeliver)
        precondition(garage.selectProject(starter.id).success)
        precondition(garage.canDeliver && !garage.owns(engine))
        let restore = AlloyGarageStore(defaults: defaults)
        precondition(restore.activeProject.id == starter.id && restore.clientProject?.id == client.id && restore.canDeliver)
        let before = restore.credits
        precondition(restore.deliverOrder().success && restore.credits == before + order.reward)
        precondition(restore.activeOrder == nil && !restore.availableOrders.contains(order) && restore.personalCount == 1)
        precondition(!restore.deliverOrder().success && !restore.selectProject(client.id).success)

        let starterColor = restore.paintHex(for: starter)
        let paint = restore.parts(for: .paint)[2]
        precondition(restore.install(paint).success)
        precondition(restore.paintHex(for: restore.activeProject) == paint.paintHex)
        let show = restore.availableShows.first { $0.category == .paint }!
        let judged = restore.enterShow(show)
        precondition(judged.won && judged.reward == show.reward && restore.hasWon(show.id))
        let showBalance = restore.credits
        precondition(restore.enterShow(show).reward == 0 && restore.credits == showBalance)
        precondition(restore.install(restore.parts(for: .paint)[3]).success)
        precondition(restore.enterShow(show).reward == show.reward / 4)
        precondition(restore.install(restore.parts(for: .paint)[0]).success && restore.paintHex(for: restore.activeProject) == starterColor)

        let circuit = restore.circuits[0]
        let race = restore.availableRaces.first { $0.circuitID == circuit.id }!
        let prior = restore.credits
        let rejected = restore.runTrack(circuit, shifts: [], race: race)
        precondition(!rejected.won && restore.credits == prior)
        precondition(!restore.runTrack(restore.circuits[1], shifts: [1], race: race).won)
        let result = restore.runTrack(circuit, shifts: [1, 1, 1], race: race)
        precondition(result.won && result.time <= race.targetTime && restore.hasWon(race.id))
        precondition(restore.credits == prior + result.reward)

        let level1 = restore.upgrades.first { $0.facility == .supply && $0.level == 1 }!
        let level2 = restore.upgrades.first { $0.facility == .supply && $0.level == 2 }!
        precondition(!restore.canUpgrade(level2) && !restore.buyUpgrade(level2).success)
        let list = restore.parts(for: .wheels)[1]
        let price = restore.price(for: list)
        precondition(restore.canUpgrade(level1) && restore.buyUpgrade(level1).success)
        precondition(restore.workshopLevel == 2 && restore.price(for: list) == price * 96 / 100)
        let car = restore.availableCars.min { $0.price < $1.price }!
        precondition(!restore.createProject(named: " ", car: car).success)
        precondition(restore.createProject(named: "  Club Special  ", car: car).success)
        precondition(restore.activeProject.carID == car.id && restore.activeProject.name == "Club Special")
        precondition(restore.projects.count == 2 && restore.history.count > 10)
        let recovered = AlloyGarageStore(defaults: defaults)
        precondition(recovered.activeProject == restore.activeProject && recovered.credits == restore.credits)
        precondition(recovered.history == restore.history && recovered.hasWon(race.id) && recovered.isUpgradeInstalled(level1))
        let secondCar = recovered.activeProject
        let valuation = recovered.resaleValue(for: secondCar)
        let tradeBalance = recovered.credits
        precondition(recovered.sellProject(secondCar.id).success)
        precondition(recovered.credits == tradeBalance + valuation && recovered.activeProject.id == starter.id)
        precondition(!recovered.sellProject(starter.id).success && !recovered.sellProject(secondCar.id).success)
        verifyRecovery(defaults)
        print("Verified garage persistence, component ownership, client handover, timing, races, exhibitions, and expansion.")
    }

    @MainActor
    static func verifyRecovery(_ defaults: UserDefaults) {
        let vault = AlloyVault(defaults: defaults)
        var empty = AlloyLedger.newGarage()
        empty.credits = 0
        vault.write(empty)
        let shop = AlloyGarageStore(defaults: defaults)
        let order = shop.availableOrders[0]
        precondition(shop.acceptOrder(order).success)
        let engine = shop.parts(for: .engine)[1]
        precondition(!shop.install(engine).success)
        let circuit = shop.circuits[0]
        while shop.credits < engine.price {
            let lap = shop.runTrack(circuit, shifts: [0, 0, 0, 0])
            precondition(lap.reward >= 90)
        }
        precondition(shop.install(engine).success)
        _ = shop.runTrack(circuit, shifts: [0, 0, 0, 0])
        precondition(shop.deliverOrder().success)
    }

    static func verifyCatalog() {
        precondition(AlloyCatalog.cars.count == 48 && AlloyCatalog.orders.count == 150)
        precondition(AlloyCatalog.parts.count == 125 && AlloyCatalog.circuits.count == 36)
        precondition(AlloyCatalog.shows.count == 45 && AlloyCatalog.races.count == 72)
        precondition(Set(AlloyCatalog.orders.map(\.id)).count == AlloyCatalog.orders.count)
        precondition(Set(AlloyCatalog.races.map(\.id)).count == AlloyCatalog.races.count)
        precondition(Set(AlloyCatalog.shows.map(\.id)).count == AlloyCatalog.shows.count)
        for order in AlloyCatalog.orders {
            let car = AlloyCatalog.carIndex[order.carID]!
            let target = order.target - car.stats.value(for: order.requiredCategory)
            let choices = AlloyCatalog.options(in: order.requiredCategory).filter { $0.stats.value(for: order.requiredCategory) >= target }
            precondition(!choices.isEmpty && choices.contains { $0.price < order.reward })
        }
    }

    static func verifyTrackPhysics() {
        let starter = AlloyCatalog.cars[0]
        let circuit = AlloyCatalog.circuits[0]
        let slow = AlloyTelemetry.lapTime(on: circuit, stats: starter.stats, precision: 0.2)
        let fast = AlloyTelemetry.lapTime(on: circuit, stats: starter.stats, precision: 0.9)
        precondition(slow > fast && AlloyTelemetry.averageShift([0, .nan]) == nil)
        for race in AlloyCatalog.races {
            let track = AlloyCatalog.circuitIndex[race.circuitID]!
            var build = AlloyProject(id: UUID(), name: "Circuit", carID: "ravenport-gt", isClient: false)
            for category in AlloyCategory.allCases {
                build.fit(AlloyCatalog.options(in: category).last!)
            }
            precondition(AlloyTelemetry.lapTime(on: track, stats: AlloyCatalog.stats(for: build), precision: 1) <= race.targetTime)
        }
    }
}

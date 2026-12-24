import Foundation

struct CamberQualification: Identifiable {
    let title: String
    let value: Int
    let target: Int
    var id: String { title }
    var passed: Bool { value >= target }
    var fraction: Double { min(1, Double(max(0, value)) / Double(max(1, target))) }
}

struct CamberCareerEvidence {
    let ledger: AlloyLedger
    let book: CamberCareerBook
    let cars: [AlloyCar]
    let builds: [AlloyProject]
    let specs: [AlloyStats]
    let parts: [AlloyPart]
    let trips: [AlloyCircuit]
    let delivered: [AlloyOrder]
    let raceWins: [AlloyRace]
    let showWins: [AlloyShow]

    init(_ ledger: AlloyLedger) {
        self.ledger = ledger
        let book = ledger.books
        self.book = book
        builds = ledger.projects.filter { !$0.isClient }
        cars = builds.map { AlloyCatalog.car(for: $0) }
        specs = builds.map { AlloyCatalog.stats(for: $0) }
        let owned = Set(ledger.projects.flatMap(\.inventory)).union(book.items("parts"))
        parts = owned.compactMap { AlloyCatalog.partIndex[$0] }
        let visited = ledger.projects.reduce(into: book.items("circuits")) { $0.formUnion($1.bestLap.keys) }
        trips = visited.compactMap { AlloyCatalog.circuitIndex[$0] }
        delivered = ledger.fulfilled.union(book.items("delivered-orders")).compactMap { AlloyCatalog.orderIndex[$0] }
        raceWins = AlloyCatalog.races.filter { ledger.wins.contains($0.id) }
        showWins = AlloyCatalog.shows.filter { ledger.wins.contains($0.id) }
    }

    func reading(_ title: String, _ value: Int, _ target: Int) -> CamberQualification {
        .init(title: title, value: value, target: target)
    }

    func history(_ key: String, _ title: String, _ target: Int) -> CamberQualification {
        reading(title, book.count(key), target)
    }

    func collected(_ key: String, _ title: String, _ target: Int) -> CamberQualification {
        reading(title, book.items(key).count, target)
    }

    func garageSize(_ target: Int) -> CamberQualification {
        reading("Personal project bays occupied", builds.count, target)
    }

    func bodyVariety(_ target: Int) -> CamberQualification {
        reading("Body styles in the garage", Set(cars.map(\.bodyStyle)).count, target)
    }

    func modelVariety(_ target: Int) -> CamberQualification {
        reading("Different models in the garage", Set(cars.map(\.id)).count, target)
    }

    func bodyStyle(_ style: String, _ target: Int) -> CamberQualification {
        reading("\(style) projects in the garage", cars.filter { $0.bodyStyle == style }.count, target)
    }

    func vintage(_ first: Int, _ last: Int, _ target: Int) -> CamberQualification {
        reading("Projects from \(first)–\(last)", cars.filter { (first...last).contains($0.year) }.count, target)
    }

    func yearSpan(_ target: Int) -> CamberQualification {
        let years = cars.map(\.year)
        return reading("Years between oldest and newest cars", (years.max() ?? 0) - (years.min() ?? 0), target)
    }

    func decades(_ target: Int) -> CamberQualification {
        reading("Different model decades", Set(cars.map { $0.year / 10 }).count, target)
    }

    func testedBuilds(_ target: Int) -> CamberQualification {
        reading("Personal builds with a verified current setup", builds.filter(\.tested).count, target)
    }

    func multiCircuitBuild(_ target: Int) -> CamberQualification {
        reading("Circuits logged by one personal project", builds.map { $0.bestLap.count }.max() ?? 0, target)
    }

    func carCollectionValue(_ target: Int) -> CamberQualification {
        reading("Catalog value of personal chassis", cars.reduce(0) { $0 + $1.price }, target)
    }

    func highestPower(_ target: Int) -> CamberQualification {
        reading("Peak horsepower in personal garage", specs.map(\.power).max() ?? 0, target)
    }

    func maximumGain(_ stat: KeyPath<AlloyStats, Int>, name: String, target: Int) -> CamberQualification {
        let gains = zip(cars, specs).map { $1[keyPath: stat] - $0.stats[keyPath: stat] }
        return reading(name + " gain on one personal project", gains.max() ?? 0, target)
    }

    func matchingPerformance(hp: Int, grip: Int, handling: Int, count: Int) -> CamberQualification {
        reading("Projects at \(hp) hp / \(grip) grip / \(handling) handling",
                specs.filter { $0.power >= hp && $0.grip >= grip && $0.handling >= handling }.count, count)
    }

    func certifiedStyle(_ score: Int, count: Int) -> CamberQualification {
        let good = zip(builds, specs).filter { $0.0.tested && $0.1.style >= score }
        return reading("Tested personal builds with \(score)+ style", good.count, count)
    }

    func stockVerified(_ target: Int) -> CamberQualification {
        reading("Tested personal cars in factory trim", builds.filter { $0.tested && $0.installed.isEmpty }.count, target)
    }

    func verifiedInStyle(_ style: String, _ target: Int) -> CamberQualification {
        let pairs = zip(cars, builds).filter { $0.0.bodyStyle == style && $0.1.tested }
        return reading("Tested \(style.lowercased()) projects", pairs.count, target)
    }

    func allRounder(_ minValue: Int, _ target: Int) -> CamberQualification {
        reading("Builds at \(minValue)+ grip, handling and style",
                specs.filter { min($0.grip, $0.handling, $0.style) >= minValue }.count, target)
    }

    func modifiedCategories(_ target: Int) -> CamberQualification {
        reading("Most systems tuned on one personal project", builds.map { $0.installed.count }.max() ?? 0, target)
    }

    func equipmentPair(_ left: AlloyCategory, _ right: AlloyCategory, _ target: Int) -> CamberQualification {
        reading("Personal projects with aftermarket \(left.title.lowercased()) and \(right.title.lowercased())",
                builds.filter { $0.installedID(for: left) != nil && $0.installedID(for: right) != nil }.count, target)
    }

    func partVariety(_ category: AlloyCategory, _ target: Int) -> CamberQualification {
        reading("Distinct \(category.title.lowercased()) options collected", parts.filter { $0.category == category }.count, target)
    }

    func catalogDepth(_ target: Int) -> CamberQualification {
        reading("Aftermarket catalogs sampled", Set(parts.map(\.category)).count, target)
    }

    func partsInCollection(_ target: Int) -> CamberQualification {
        reading("Aftermarket part designs collected", parts.count, target)
    }

    func spareChoices(_ target: Int) -> CamberQualification {
        let spares = builds.reduce(0) { $0 + $1.inventory.subtracting($1.installed.values).count }
        return reading("Unfitted owned options across personal builds", spares, target)
    }

    func finishVariety(_ target: Int) -> CamberQualification {
        let shades = builds.map { project in
            project.installedID(for: .paint).flatMap { AlloyCatalog.partIndex[$0]?.paintHex } ?? AlloyCatalog.car(for: project).paintHex
        }
        return reading("Different visible finishes in the garage", Set(shades).count, target)
    }

    func budgetFinds(_ cap: Int, _ target: Int) -> CamberQualification {
        reading("Part designs collected at list price ≤ \(cap)", parts.filter { $0.price <= cap }.count, target)
    }

    func partsOnOneProject(_ target: Int) -> CamberQualification {
        reading("Part options owned by a single personal project", builds.map { $0.inventory.count }.max() ?? 0, target)
    }

    func clientsServed(_ target: Int) -> CamberQualification {
        reading("Different clients served", Set(delivered.map(\.client)).count, target)
    }

    func uniqueBriefs(_ target: Int) -> CamberQualification {
        reading("Different commissions delivered", delivered.count, target)
    }

    func repeatCustomers(_ visits: Int, _ target: Int) -> CamberQualification {
        let groups = Dictionary(grouping: delivered, by: \.client)
        return reading("Clients with \(visits)+ different completed briefs", groups.values.filter { $0.count >= visits }.count, target)
    }

    func orderDiscipline(_ category: AlloyCategory, _ target: Int) -> CamberQualification {
        reading("Unique \(category.title.lowercased()) briefs delivered", delivered.filter { $0.requiredCategory == category }.count, target)
    }

    func serviceBreadth(_ target: Int) -> CamberQualification {
        reading("Commission categories delivered", Set(delivered.map(\.requiredCategory)).count, target)
    }

    func deliveryBodies(_ target: Int) -> CamberQualification {
        let bodies = delivered.compactMap { AlloyCatalog.carIndex[$0.carID]?.bodyStyle }
        return reading("Client body styles delivered", Set(bodies).count, target)
    }

    func highValueOrders(_ floor: Int, _ target: Int) -> CamberQualification {
        reading("Commissions worth \(floor)+ credits delivered", delivered.filter { $0.reward >= floor }.count, target)
    }

    func distinctCircuits(_ target: Int) -> CamberQualification {
        reading("Different circuits logged", trips.count, target)
    }

    func technicalVenues(_ target: Int) -> CamberQualification {
        reading("Visited tracks with 3.5+ corners per km", trips.filter { Double($0.corners) / $0.lengthKM >= 3.5 }.count, target)
    }

    func flowingVenues(_ target: Int) -> CamberQualification {
        reading("Visited tracks below 2.5 corners per km", trips.filter { Double($0.corners) / $0.lengthKM < 2.5 }.count, target)
    }

    func longVenues(_ target: Int) -> CamberQualification {
        reading("Visited tracks at least 4 km long", trips.filter { $0.lengthKM >= 4 }.count, target)
    }

    func looseVenues(_ target: Int) -> CamberQualification {
        reading("Visited tracks with traction below 0.96", trips.filter { $0.traction < 0.96 }.count, target)
    }

    func distance(_ target: Int) -> CamberQualification {
        reading("Timed distance in km", book.count("distance-m") / 1000, target)
    }

    func averagePrecision(_ target: Int) -> CamberQualification {
        reading("Career average shift precision (%)", book.count("shift-points") / max(1, book.count("laps")), target)
    }

    func raceTitles(_ target: Int) -> CamberQualification {
        reading("Different races won", raceWins.count, target)
    }

    func dualRaceVenues(_ target: Int) -> CamberQualification {
        let byVenue = Dictionary(grouping: raceWins, by: \.circuitID)
        return reading("Venues with both race titles", byVenue.values.filter { $0.count >= 2 }.count, target)
    }

    func winningVenues(_ target: Int) -> CamberQualification {
        reading("Venues with a race win", Set(raceWins.map(\.circuitID)).count, target)
    }

    func advancedWins(_ minimum: Int, _ target: Int) -> CamberQualification {
        reading("Wins in races requiring \(minimum)+ reputation", raceWins.filter { $0.reputation >= minimum }.count, target)
    }

    func exhibitionTitles(_ target: Int) -> CamberQualification {
        reading("Different exhibitions won", showWins.count, target)
    }

    func exhibitionSpecialties(_ target: Int) -> CamberQualification {
        reading("Exhibition categories won", Set(showWins.map(\.category)).count, target)
    }

    func showCategory(_ category: AlloyCategory, _ target: Int) -> CamberQualification {
        reading("\(category.title) exhibitions won", showWins.filter { $0.category == category }.count, target)
    }

    func bestShow(_ target: Int) -> CamberQualification {
        reading("Highest judging score", max(ledger.showBests?.values.max() ?? 0, book.count("jury-best")), target)
    }

    func winningScores(_ score: Int, _ target: Int) -> CamberQualification {
        reading("Exhibitions won with \(score)+ points", (ledger.showBests ?? [:]).values.filter { $0 >= score }.count, target)
    }

    func facilityTier(_ facility: AlloyFacility, title: String, target: Int) -> CamberQualification {
        reading(title + " facility tier", ledger.facilityLevel(facility), target)
    }

    func upgradedStations(_ target: Int) -> CamberQualification {
        let types: [AlloyFacility] = [.lift, .supply, .telemetry, .studio]
        return reading("Facility families with an upgrade", types.filter { ledger.facilityLevel($0) > 0 }.count, target)
    }

    func workshopInvestments(_ target: Int) -> CamberQualification {
        reading("Catalog value of installed facilities", ledger.upgrades.compactMap { AlloyCatalog.upgradeIndex[$0]?.price }.reduce(0,+), target)
    }

    func accountVolume(_ account: CamberCashAccount, _ target: Int) -> CamberQualification {
        reading(account.title + " turnover in credits", book.turnover(account), target)
    }

    func tradingProfit(_ target: Int) -> CamberQualification {
        reading("Net earnings excluding program awards", max(0, book.totalIncome() - book.turnover(.awards) - book.totalCosts()), target)
    }

    func revenueSources(_ target: Int) -> CamberQualification {
        let accounts: [CamberCashAccount] = [.commissions, .testing, .racing, .exhibitions, .trade]
        return reading("Income streams used outside awards", accounts.filter { book.turnover($0) > 0 }.count, target)
    }

    func fundedSession(_ target: Int) -> CamberQualification {
        reading("Test and race earnings", book.turnover(.testing) + book.turnover(.racing), target)
    }

    func savings(_ target: Int) -> CamberQualification {
        reading("Credits available in workshop", ledger.credits, target)
    }

    func reputation(_ target: Int) -> CamberQualification {
        reading("Workshop reputation", ledger.reputation, target)
    }
}

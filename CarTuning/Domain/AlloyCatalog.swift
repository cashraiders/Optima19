import Foundation

extension AlloyCustomer {
    var article: String {
        guard let first = trade.lowercased().first else { return "a" }
        return "aeiou".contains(first) ? "an" : "a"
    }
}

enum AlloyCatalog {
    static let cars = AlloyMotorPool.all
    static let orders = AlloyCommissionBook.all
    static let circuits = AlloyProvingGrounds.all
    static let races = AlloyRaceCalendar.all
    static let shows = AlloyShowCalendar.all
    static let upgrades = AlloyFacilityPlans.all
    static let parts = AlloyEngineStock.all + AlloySuspensionStock.all + AlloyWheelsStock.all + AlloyBodyStock.all + AlloyPaintStock.all
    static let carIndex = Dictionary(uniqueKeysWithValues: cars.map { ($0.id, $0) })
    static let partIndex = Dictionary(uniqueKeysWithValues: (parts + AlloyCategory.allCases.map { factoryPart(for: $0) }).map { ($0.id, $0) })
    static let showIndex = Dictionary(uniqueKeysWithValues: shows.map { ($0.id, $0) })
    static let orderIndex = Dictionary(uniqueKeysWithValues: orders.map { ($0.id, $0) })
    static let circuitIndex = Dictionary(uniqueKeysWithValues: circuits.map { ($0.id, $0) })
    static let upgradeIndex = Dictionary(uniqueKeysWithValues: upgrades.map { ($0.id, $0) })
    static let stockByCategory = Dictionary(grouping: parts, by: \.category)

    static func factoryPart(for category: AlloyCategory) -> AlloyPart {
        let label = category == .body ? "Bodywork" : category.title
        return AlloyPart(id: "factory-\(category.rawValue)", name: "Factory \(label)", detail: "The original specification supplied with this car.", category: category, price: 0, paintHex: nil, stats: AlloyStats(power: 0, grip: 0, handling: 0, style: 0))
    }

    static func car(for project: AlloyProject) -> AlloyCar {
        carIndex[project.carID] ?? cars[0]
    }

    static func stats(for project: AlloyProject) -> AlloyStats {
        project.installed.values.compactMap { partIndex[$0] }.reduce(car(for: project).stats) { $0.combining($1.stats) }
    }

    static func options(in category: AlloyCategory) -> [AlloyPart] {
        [factoryPart(for: category)] + (stockByCategory[category] ?? [])
    }
}

enum AlloyTelemetry {
    static func averageShift(_ samples: [Double]) -> Double? {
        guard !samples.isEmpty, samples.allSatisfy(\.isFinite) else { return nil }
        return samples.reduce(0) { $0 + min(1, max(0, $1)) } / Double(samples.count)
    }

    static func lapTime(on circuit: AlloyCircuit, stats: AlloyStats, precision: Double) -> Double {
        let cornerDensity = Double(circuit.corners) / circuit.lengthKM
        let straightShare = min(0.82, max(0.38, 0.94 - cornerDensity * 0.088))
        let straightSpeed = 78 + sqrt(Double(stats.power)) * 6.35
        let cornerSpeed = 46 + Double(stats.grip) * 0.55 + Double(stats.handling) * 0.46
        let pace = 1 / (straightShare / straightSpeed + (1 - straightShare) / cornerSpeed)
        let elapsed = circuit.lengthKM * 3600 / (pace * circuit.traction) + Double(circuit.corners) * 0.65
        return (elapsed * (1.12 - 0.16 * precision) * 100).rounded() / 100
    }

    static func showScore(_ show: AlloyShow, project: AlloyProject, studio: Int) -> Int {
        let specification = AlloyCatalog.stats(for: project)
        let featured = project.installedID(for: show.category).flatMap { AlloyCatalog.partIndex[$0] }
        let featureValue = featured?.stats.value(for: show.category) ?? 0
        let multiplier = show.category == .engine ? 0.15 : 0.6
        return specification.style + Int(Double(featureValue) * multiplier) + project.installed.count + studio * 2
    }
}

extension Notification.Name {
    static let alloyLapRecorded = Notification.Name("alloy.workshop.lapRecorded")
}

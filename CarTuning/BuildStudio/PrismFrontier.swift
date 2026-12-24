import Foundation

enum PrismTradeMeasure: String, CaseIterable, Identifiable {
    case focus = "Focus score"
    case pace = "Lap time"
    case power = "Power"
    case grip = "Grip"
    case handling = "Handling"
    case style = "Style"
    case paired = "Chassis balance"
    var id: String { rawValue }

    func utility(_ draft: PrismDraft, bench: PrismBench, focus: PrismFocus, circuit: AlloyCircuit) -> Double {
        switch self {
        case .focus: focus.score(draft, bench: bench)
        case .pace: -bench.time(draft, circuit: circuit, precision: 0.8)
        case .power: Double(bench.stats(draft).power)
        case .grip: Double(bench.stats(draft).grip)
        case .handling: Double(bench.stats(draft).handling)
        case .style: Double(bench.stats(draft).style)
        case .paired: Double(min(bench.stats(draft).grip, bench.stats(draft).handling))
        }
    }

    func display(_ value: Double) -> String {
        switch self {
        case .pace: String(format: "%.2f s", -value)
        case .focus: String(format: "%.2f", value)
        case .power: "\(Int(value.rounded())) hp"
        default: "\(Int(value.rounded())) pts"
        }
    }

    func difference(_ value: Double) -> String {
        switch self {
        case .pace: PrismNotation.signedTime(-value)
        case .focus: String(format: "%+.2f", value)
        default: PrismNotation.signed(Int(value.rounded()))
        }
    }

    func explanation() -> String {
        switch self {
        case .focus: "Keep builds with the highest selected focus score for their invoice."
        case .pace: "Keep builds with the shortest simulated lap at 80% shift precision for their invoice."
        case .paired: "Keep builds with the highest minimum of grip and handling for their invoice."
        default: "Keep builds with the strongest " + rawValue.lowercased() + " rating for their invoice."
        }
    }
}

struct PrismTradePoint: Identifiable {
    let part: AlloyPart
    let invoice: Int
    let utility: Double
    var id: String { part.id }

    func within(_ limit: Int) -> Bool { invoice <= limit }
    func costDelta(from other: Self) -> Int { invoice - other.invoice }
    func utilityDelta(from other: Self) -> Double { utility - other.utility }

    func dominates(_ other: Self) -> Bool {
        invoice <= other.invoice && utility >= other.utility && (invoice < other.invoice || utility > other.utility)
    }

    func sortsBefore(_ other: Self) -> Bool {
        if invoice != other.invoice { return invoice < other.invoice }
        if utility != other.utility { return utility > other.utility }
        return part.name < other.part.name
    }

    func incrementalYield(over previous: Self) -> Double? {
        let added = costDelta(from: previous)
        guard added > 0 else { return nil }
        return utilityDelta(from: previous) * 1000 / Double(added)
    }
}

struct PrismTradeStudy {
    let points: [PrismTradePoint]
    let frontier: [PrismTradePoint]
    let current: PrismTradePoint
    let limit: Int

    init(query: PrismShopQuery, measure: PrismTradeMeasure, circuit: AlloyCircuit) {
        let currentID = query.draft.part(in: query.category).id
        let observations = AlloyCatalog.options(in: query.category).map { part in
            PrismTradePoint(part: part, invoice: query.finalInvoice(part),
                            utility: measure.utility(query.draft.replacing(part), bench: query.bench, focus: query.focus, circuit: circuit))
        }.sorted { $0.sortsBefore($1) }
        points = observations
        frontier = Self.efficientPoints(observations)
        current = observations.first { $0.id == currentID }!
        limit = min(query.budget, query.bench.funds)
    }

    static func efficientPoints(_ points: [PrismTradePoint]) -> [PrismTradePoint] {
        let sorted = points.sorted { $0.sortsBefore($1) }
        var best = -Double.infinity
        return sorted.filter {
            guard $0.utility > best else { return false }
            best = $0.utility
            return true
        }
    }

    func strongestWithinBudget() -> PrismTradePoint? {
        frontier.last { $0.within(limit) }
    }

    func cheapestMatch() -> PrismTradePoint? {
        frontier.first { $0.utility >= current.utility }
    }

    func economicalImprovement() -> PrismTradePoint? {
        frontier.first { $0.utility > current.utility && $0.within(limit) }
    }

    func preceding(_ point: PrismTradePoint) -> PrismTradePoint? {
        frontier.last { $0.invoice < point.invoice }
    }

    func shortfall(_ point: PrismTradePoint) -> Int {
        max(0, point.invoice - limit)
    }

    func savingsWithoutLoss() -> Int {
        cheapestMatch().map { max(0, current.costDelta(from: $0)) } ?? 0
    }

    func witness(against point: PrismTradePoint) -> PrismTradePoint? {
        frontier.first { $0.dominates(point) }
    }

    func locate(_ id: String?) -> PrismTradePoint {
        points.first { $0.id == id } ?? strongestWithinBudget() ?? current
    }

    func visiblePoints(onlyEfficient: Bool) -> [PrismTradePoint] {
        onlyEfficient ? frontier : points
    }

    func normalizedUtility(_ point: PrismTradePoint) -> Double {
        let minimum = points.map(\.utility).min() ?? 0
        let maximum = frontier.last?.utility ?? minimum
        return maximum == minimum ? 1 : (point.utility - minimum) / (maximum - minimum)
    }

    func normalizedPrice(_ point: PrismTradePoint) -> Double {
        let bottom = points.first?.invoice ?? 0
        let top = points.last?.invoice ?? bottom
        return top == bottom ? 0 : Double(point.invoice - bottom) / Double(top - bottom)
    }
}

enum PrismNotation {
    static func signed(_ value: Int) -> String { value > 0 ? "+\(value)" : String(value) }
    static func signedTime(_ time: Double) -> String { String(format: "%+.2f s", time) }
    static func percent(_ value: Double) -> String { "\(Int((value * 100).rounded()))%" }
}

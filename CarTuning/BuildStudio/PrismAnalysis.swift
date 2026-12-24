import Foundation

struct PrismComparison {
    let a: PrismDraft
    let b: PrismDraft
    let bench: PrismBench

    func select(_ slot: PrismSlot) -> PrismDraft { slot == .a ? a : b }

    func metric(_ axis: PrismAxis, slot: PrismSlot) -> Int {
        axis.read(bench.stats(select(slot)))
    }

    func difference(_ axis: PrismAxis) -> Int {
        metric(axis, slot: .b) - metric(axis, slot: .a)
    }

    func invoiceDifference() -> Int { bench.total(b) - bench.total(a) }
    func changedSystems() -> [AlloyCategory] { b.changed(from: a) }

    func winner(_ axis: PrismAxis) -> String {
        switch difference(axis) {
        case 0: "Level"
        case 1...: "B"
        default: "A"
        }
    }

    func dominant() -> PrismSlot? {
        let changes = PrismAxis.allCases.map { difference($0) }
        let cost = invoiceDifference()
        if cost <= 0, changes.allSatisfy({ $0 >= 0 }), cost < 0 || changes.contains(where: { $0 > 0 }) { return .b }
        if cost >= 0, changes.allSatisfy({ $0 <= 0 }), cost > 0 || changes.contains(where: { $0 < 0 }) { return .a }
        return nil
    }

    func verdict() -> String {
        if let winner = dominant() {
            return "Build " + winner.rawValue + " matches or improves every rating at an equal or lower invoice."
        }
        if changedSystems().isEmpty { return "The two slots use the same components." }
        if PrismAxis.allCases.allSatisfy({ difference($0) == 0 }), invoiceDifference() == 0 {
            return "Both sets of parts produce identical ratings and invoices."
        }
        return "Each build trades a rating or purchase cost for another advantage."
    }

    func componentDelta(_ category: AlloyCategory) -> Int {
        bench.quote(b.part(in: category)) - bench.quote(a.part(in: category))
    }

    func paintChange() -> Int {
        Int((bench.paint(a).distance(to: bench.paint(b)) * 100).rounded())
    }

    func lapDelta(on circuit: AlloyCircuit, precision: Double) -> Double {
        bench.time(b, circuit: circuit, precision: precision) - bench.time(a, circuit: circuit, precision: precision)
    }

    func categoryDescription(_ category: AlloyCategory) -> String {
        let before = a.part(in: category).name, after = b.part(in: category).name
        return before == after ? before : before + " → " + after
    }
}

struct PrismRaceEstimate: Identifiable {
    let race: AlloyRace
    let lap: Double
    var id: String { race.id }

    func margin() -> Double { race.targetTime - lap }
    func qualifies() -> Bool { margin() >= 0 }
    func gapText() -> String { String(format: "%.2f s %@", abs(margin()), qualifies() ? "under" : "over") }
}

struct PrismShowEstimate: Identifiable {
    let show: AlloyShow
    let score: Int
    var id: String { show.id }

    func margin() -> Int { score - show.targetStyle }
    func qualifies() -> Bool { margin() >= 0 }
    func scoreText() -> String { "\(score) / \(show.targetStyle)" }
}

struct PrismForecast {
    let draft: PrismDraft
    let bench: PrismBench

    func lap(_ circuit: AlloyCircuit, precision: Double) -> Double {
        bench.time(draft, circuit: circuit, precision: min(1, max(0, precision)))
    }

    func stockLap(_ circuit: AlloyCircuit, precision: Double) -> Double {
        AlloyTelemetry.lapTime(on: circuit, stats: bench.chassis.stats, precision: precision)
    }

    func improvement(_ circuit: AlloyCircuit, precision: Double) -> Double {
        stockLap(circuit, precision: precision) - lap(circuit, precision: precision)
    }

    func averageSpeed(_ circuit: AlloyCircuit, precision: Double) -> Double {
        circuit.lengthKM * 3600 / lap(circuit, precision: precision)
    }

    func personalBestGap(_ circuit: AlloyCircuit, precision: Double) -> Double? {
        bench.project.bestLap[circuit.id].map { lap(circuit, precision: precision) - $0 }
    }

    func sensitivity(_ circuit: AlloyCircuit) -> Double {
        lap(circuit, precision: 0) - lap(circuit, precision: 1)
    }

    func raceEstimates(_ races: [AlloyRace], precision: Double) -> [PrismRaceEstimate] {
        races.compactMap { race in
            AlloyCatalog.circuitIndex[race.circuitID].map { PrismRaceEstimate(race: race, lap: lap($0, precision: precision)) }
        }
        .sorted { abs($0.margin()) < abs($1.margin()) }
    }

    func showEstimates(_ shows: [AlloyShow]) -> [PrismShowEstimate] {
        shows.map { PrismShowEstimate(show: $0, score: bench.showScore(draft, show: $0)) }
            .sorted { abs($0.margin()) < abs($1.margin()) }
    }

    func threshold(for race: AlloyRace) -> Double? {
        guard let circuit = AlloyCatalog.circuitIndex[race.circuitID] else { return nil }
        if lap(circuit, precision: 0) <= race.targetTime { return 0 }
        guard lap(circuit, precision: 1) <= race.targetTime else { return nil }
        var below = 0.0, above = 1.0
        for _ in 0..<12 {
            let middle = (below + above) / 2
            if lap(circuit, precision: middle) <= race.targetTime { above = middle } else { below = middle }
        }
        return above
    }

    func thresholdText(for race: AlloyRace) -> String {
        if let precision = threshold(for: race) { return "\(Int(ceil(precision * 100)))% precision" }
        return "More performance needed"
    }
}

struct PrismInvoice {
    let draft: PrismDraft
    let bench: PrismBench

    func ownedCount() -> Int {
        draft.selection().filter { draft.aftermarket($0.category) && bench.quote($0) == 0 }.count
    }

    func costShare(_ category: AlloyCategory) -> Double {
        let total = bench.total(draft)
        return total == 0 ? 0 : Double(bench.quote(draft.part(in: category))) / Double(total)
    }

    func mostExpensive() -> AlloyPart? {
        bench.purchases(draft).max { bench.quote($0) < bench.quote($1) }
    }

    func greatestContributor(to axis: PrismAxis) -> AlloyPart? {
        let positivelyRated = draft.selection().filter { axis.read($0.stats) > 0 }
        return positivelyRated.max { axis.read($0.stats) < axis.read($1.stats) }
    }

    func costPerGain(_ axis: PrismAxis) -> Double? {
        let added = axis.gain(bench.stats(draft), over: bench.chassis.stats)
        guard added > 0 else { return nil }
        return Double(bench.total(draft)) / Double(added)
    }

    func missingFunds(budget: Int) -> Int {
        max(0, -bench.remaining(draft, limit: budget))
    }

    func changeSummary() -> String {
        let changes = draft.changed(from: bench.fitted)
        return changes.isEmpty ? "Matches the fitted setup" : changes.map(\.title).joined(separator: ", ")
    }

    func cheaperSwap(in category: AlloyCategory, focus: PrismFocus) -> AlloyPart? {
        let current = draft.part(in: category)
        let alternatives = AlloyCatalog.options(in: category).filter { bench.quote($0) < bench.quote(current) }
        return alternatives.max {
            focus.score(draft.replacing($0), bench: bench) < focus.score(draft.replacing($1), bench: bench)
        }
    }
}

enum PrismPartOrder: String, CaseIterable {
    case price = "Cost"
    case utility = "Focus score"
    case impact = "Rating gain"
    case name = "Name"
}

struct PrismShopQuery {
    let draft: PrismDraft
    let bench: PrismBench
    let category: AlloyCategory
    let focus: PrismFocus
    let budget: Int

    func finalInvoice(_ part: AlloyPart) -> Int { bench.total(draft.replacing(part)) }

    func fitsBudget(_ part: AlloyPart) -> Bool { finalInvoice(part) <= min(budget, bench.funds) }

    func ratingGain(_ part: AlloyPart) -> Int {
        part.stats.value(for: category) - draft.part(in: category).stats.value(for: category)
    }

    func scoreDelta(_ part: AlloyPart) -> Double {
        focus.score(draft.replacing(part), bench: bench) - focus.score(draft, bench: bench)
    }

    func matches(_ part: AlloyPart, text: String) -> Bool {
        text.isEmpty || part.name.localizedCaseInsensitiveContains(text) || part.detail.localizedCaseInsensitiveContains(text)
    }

    func results(search: String, ownedOnly: Bool, withinBudget: Bool, sort: PrismPartOrder) -> [AlloyPart] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let options = AlloyCatalog.options(in: category).filter {
            matches($0, text: term) && (!ownedOnly || bench.quote($0) == 0) && (!withinBudget || fitsBudget($0))
        }
        return options.sorted { left, right in
            let lhs = rank(left, using: sort), rhs = rank(right, using: sort)
            return lhs == rhs ? left.name < right.name : lhs < rhs
        }
    }

    private func rank(_ part: AlloyPart, using sort: PrismPartOrder) -> Double {
        switch sort {
        case .price: Double(bench.quote(part))
        case .utility: -scoreDelta(part)
        case .impact: -Double(ratingGain(part))
        case .name: 0
        }
    }
}

import Foundation

enum PrismRule: Hashable {
    case gain(PrismAxis, Int)
    case ceiling(PrismAxis, Int)
    case floorCount(Int)
    case ceilingCount(Int)
    case fit(AlloyCategory)
    case stock(AlloyCategory)
    case feature(AlloyCategory, Int)
    case valueLimit(Int)
    case classLimit(AlloyCategory, Int)
    case balance(Int)
    case family(String)
    case lightAtLeast(Int)
    case lightAtMost(Int)
    case saturation(Int)
    case paired(Int)
    case lapGain(String, Int)

    func observation(_ build: PrismInspection) -> PrismReading {
        switch self {
        case let .gain(axis, minimum): return .atLeast(build.gain(axis), minimum, name: axis.name + " gain")
        case let .ceiling(axis, maximum): return .atMost(build.gain(axis), maximum, name: axis.name + " gain")
        case let .floorCount(minimum): return .atLeast(build.count, minimum, name: "Aftermarket systems")
        case let .ceilingCount(maximum): return .atMost(build.count, maximum, name: "Aftermarket systems")
        case let .fit(category): return .condition(build.draft.aftermarket(category), name: "Fit aftermarket " + category.title.lowercased())
        case let .stock(category): return .condition(!build.draft.aftermarket(category), name: "Retain factory " + category.title.lowercased())
        case let .feature(category, minimum): return .atLeast(build.componentGain(category), minimum, name: category.title + " contribution")
        case let .valueLimit(limit): return .atMost(build.listValue, limit, name: "Parts list value", unit: " cr")
        case let .classLimit(category, limit): return .atMost(build.componentValue(category), limit, name: category.title + " list price", unit: " cr")
        case let .balance(limit): return .atMost(build.balance(), limit, name: "Grip / handling gain gap")
        case let .family(family): return .condition(build.pigment().family() == family, name: family + " finish")
        case let .lightAtLeast(value): return .atLeast(build.lightness(), value, name: "Finish lightness", unit: "%")
        case let .lightAtMost(value): return .atMost(build.lightness(), value, name: "Finish lightness", unit: "%")
        case let .saturation(value): return .atLeast(build.saturation(), value, name: "Finish saturation", unit: "%")
        case let .paired(value): return .atLeast(build.pairedChassisGain(), value, name: "Smaller chassis gain")
        case let .lapGain(id, value): return .atLeast(build.lapImprovement(id), value, name: "Lap improvement", unit: "%")
        }
    }
}

struct PrismReading {
    let name: String
    let current: String
    let target: String
    let satisfaction: Double
    var met: Bool { satisfaction >= 1 }

    static func atLeast(_ value: Int, _ threshold: Int, name: String, unit: String = "") -> Self {
        .init(name: name, current: "\(value)\(unit)", target: "≥ \(threshold)\(unit)",
              satisfaction: value >= threshold ? 1 : max(0, Double(value) / Double(max(1, threshold))))
    }

    static func atMost(_ value: Int, _ threshold: Int, name: String, unit: String = "") -> Self {
        .init(name: name, current: "\(value)\(unit)", target: "≤ \(threshold)\(unit)",
              satisfaction: value <= threshold ? 1 : Double(threshold + 1) / Double(value + 1))
    }

    static func condition(_ met: Bool, name: String) -> Self {
        .init(name: name, current: met ? "Pass" : "Pending", target: "Required", satisfaction: met ? 1 : 0)
    }
}

struct PrismInspection {
    let draft: PrismDraft
    let bench: PrismBench
    let stats: AlloyStats
    let count: Int
    let listValue: Int

    init(_ draft: PrismDraft, on bench: PrismBench) {
        self.draft = draft
        self.bench = bench
        stats = bench.stats(draft)
        count = draft.equippedCount()
        listValue = draft.listValue()
    }

    func gain(_ axis: PrismAxis) -> Int { axis.gain(stats, over: bench.chassis.stats) }
    func componentGain(_ category: AlloyCategory) -> Int { draft.part(in: category).stats.value(for: category) }
    func componentValue(_ category: AlloyCategory) -> Int { draft.part(in: category).price }
    func balance() -> Int { abs(gain(.grip) - gain(.handling)) }
    func pigment() -> PrismPigment { bench.paint(draft) }
    func lightness() -> Int { Int((pigment().lightness() * 100).rounded()) }
    func saturation() -> Int { Int((pigment().saturation() * 100).rounded()) }
    func pairedChassisGain() -> Int { min(gain(.grip), gain(.handling)) }

    func colorDeparture() -> Int {
        let original = PrismPigment(hex: bench.chassis.paintHex)
        return Int((pigment().distance(to: original) * 100).rounded())
    }

    func lapImprovement(_ circuitID: String) -> Int {
        guard let circuit = AlloyCatalog.circuitIndex[circuitID] else { return 0 }
        let stock = AlloyTelemetry.lapTime(on: circuit, stats: bench.chassis.stats, precision: 0.8)
        let proposed = AlloyTelemetry.lapTime(on: circuit, stats: stats, precision: 0.8)
        return Int((100 * (stock - proposed) / stock).rounded(.down))
    }
}

enum PrismSeries: String, Codable, CaseIterable, Identifiable {
    case sprint = "Powertrain"
    case chassis = "Chassis"
    case coach = "Coachwork"
    case paint = "Paint shop"
    case club = "Club sport"
    case touring = "Grand touring"
    var id: String { rawValue }
}

struct PrismBrief: Identifiable {
    let id: String
    let title: String
    let story: String
    let series: PrismSeries
    let focus: PrismFocus
    let reference: PrismDraft
    let rules: [PrismRule]
    let cap: Int

    init(_ title: String, _ story: String, series: PrismSeries, focus: PrismFocus, parts: [String], rules: [PrismRule]) {
        self.title = title
        self.id = title.lowercased().split(separator: " ").joined(separator: "-")
        self.story = story
        self.series = series
        self.focus = focus
        let equipment = parts.compactMap { AlloyCatalog.partIndex[$0] }
        let draft = equipment.reduce(PrismDraft.factory()) { $0.replacing($1) }
        self.reference = draft
        cap = ((draft.listValue() + 349) / 250) * 250
        self.rules = rules + [.valueLimit(cap)]
    }

    func inspect(_ build: PrismInspection) -> [PrismReading] {
        rules.map { $0.observation(build) }
    }

    func certified(_ build: PrismInspection) -> Bool {
        rules.allSatisfy { $0.observation(build).met }
    }

    func progress(_ build: PrismInspection) -> Double {
        rules.reduce(0) { $0 + $1.observation(build).satisfaction } / Double(max(1, rules.count))
    }

    func award() -> Int { min(900, 120 + cap / 16) }
    func reputation() -> Int { cap >= 5000 ? 3 : 2 }
    func milestoneID() -> String { "build-studio." + id }
}

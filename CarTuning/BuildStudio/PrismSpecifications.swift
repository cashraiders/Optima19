import Foundation

enum PrismAxis: String, Codable, CaseIterable, Identifiable {
    case power, grip, handling, style

    var id: String { rawValue }
    var name: String { rawValue.capitalized }

    func read(_ stats: AlloyStats) -> Int {
        switch self {
        case .power: stats.power
        case .grip: stats.grip
        case .handling: stats.handling
        case .style: stats.style
        }
    }

    func unit(_ value: Int) -> String {
        self == .power ? "\(value) hp" : "\(value) pts"
    }

    func normalized(_ stats: AlloyStats) -> Double {
        Double(read(stats)) / (self == .power ? 5 : 1)
    }

    func gain(_ proposed: AlloyStats, over reference: AlloyStats) -> Int {
        read(proposed) - read(reference)
    }
}

struct PrismDraft: Codable, Hashable {
    private(set) var choices: [AlloyCategory: String] = [:]

    static func factory() -> Self {
        var draft = Self()
        for category in AlloyCategory.allCases { draft.select(AlloyCatalog.factoryPart(for: category)) }
        return draft
    }

    static func fitted(to project: AlloyProject) -> Self {
        var draft = factory()
        for choice in project.installed {
            if let part = AlloyCatalog.partIndex[choice.value], part.category.rawValue == choice.key { draft.select(part) }
        }
        return draft
    }

    func part(in category: AlloyCategory) -> AlloyPart {
        if let identifier = choices[category], let part = AlloyCatalog.partIndex[identifier], part.category == category { return part }
        return AlloyCatalog.factoryPart(for: category)
    }

    mutating func select(_ part: AlloyPart) {
        choices[part.category] = part.id
    }

    func replacing(_ part: AlloyPart) -> Self {
        var copy = self
        copy.select(part)
        return copy
    }

    func selection() -> [AlloyPart] {
        AlloyCategory.allCases.map { part(in: $0) }
    }

    func changed(from other: Self) -> [AlloyCategory] {
        AlloyCategory.allCases.filter { part(in: $0).id != other.part(in: $0).id }
    }

    func aftermarket(_ category: AlloyCategory) -> Bool {
        part(in: category).id != AlloyCatalog.factoryPart(for: category).id
    }

    func equippedCount() -> Int {
        AlloyCategory.allCases.filter { aftermarket($0) }.count
    }

    func listValue() -> Int {
        selection().reduce(0) { $0 + $1.price }
    }

    func verified() -> Bool {
        choices.count == AlloyCategory.allCases.count && choices.allSatisfy { AlloyCatalog.partIndex[$0.value]?.category == $0.key }
    }

    func fingerprint() -> String {
        selection().map(\.id).joined(separator: "|")
    }

    func applying(to project: AlloyProject) -> AlloyProject {
        var result = project
        for category in AlloyCategory.allCases {
            result.installed[category.rawValue] = aftermarket(category) ? part(in: category).id : nil
        }
        return result
    }
}

struct PrismBench {
    let project: AlloyProject
    let chassis: AlloyCar
    let fitted: PrismDraft
    let prices: [String: Int]
    let funds: Int
    let studioLevel: Int
    let order: AlloyOrder?

    @MainActor static func capture(_ garage: AlloyGarageStore) -> Self {
        let project = garage.activeProject
        let prices = Dictionary(uniqueKeysWithValues: AlloyCatalog.partIndex.values.map { ($0.id, garage.price(for: $0)) })
        let level = garage.upgrades.filter { $0.facility == .studio && garage.isUpgradeInstalled($0) }.map(\.level).max() ?? 0
        return Self(project: project, chassis: garage.car(for: project), fitted: .fitted(to: project),
                    prices: prices, funds: garage.credits, studioLevel: level, order: project.isClient ? garage.activeOrder : nil)
    }

    func quote(_ part: AlloyPart) -> Int { prices[part.id] ?? part.price }

    func total(_ draft: PrismDraft) -> Int {
        draft.selection().reduce(0) { $0 + quote($1) }
    }

    func remaining(_ draft: PrismDraft, limit: Int) -> Int {
        min(limit, funds) - total(draft)
    }

    func savings(_ draft: PrismDraft) -> Int {
        draft.listValue() - total(draft)
    }

    func purchases(_ draft: PrismDraft) -> [AlloyPart] {
        draft.selection().filter { quote($0) > 0 }
    }

    func stats(_ draft: PrismDraft) -> AlloyStats {
        draft.selection().reduce(chassis.stats) { $0.combining($1.stats) }
    }

    func paint(_ draft: PrismDraft) -> PrismPigment {
        PrismPigment(hex: draft.part(in: .paint).paintHex ?? chassis.paintHex)
    }

    func meetsOrder(_ draft: PrismDraft) -> Bool {
        guard let order else { return true }
        return draft.aftermarket(order.requiredCategory) && stats(draft).value(for: order.requiredCategory) >= order.target
    }

    func time(_ draft: PrismDraft, circuit: AlloyCircuit, precision: Double) -> Double {
        AlloyTelemetry.lapTime(on: circuit, stats: stats(draft), precision: precision)
    }

    func showScore(_ draft: PrismDraft, show: AlloyShow) -> Int {
        AlloyTelemetry.showScore(show, project: draft.applying(to: project), studio: studioLevel)
    }
}

struct PrismPigment {
    let red: Double
    let green: Double
    let blue: Double

    init(hex: String) {
        let number = UInt32(hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")), radix: 16) ?? 0
        red = Double((number >> 16) & 255) / 255
        green = Double((number >> 8) & 255) / 255
        blue = Double(number & 255) / 255
    }

    func chroma() -> Double {
        max(red, green, blue) - min(red, green, blue)
    }

    func hue() -> Double {
        let range = chroma()
        guard range > 0.00001 else { return 0 }
        let top = max(red, green, blue)
        let sector: Double
        if top == red { sector = (green - blue) / range }
        else if top == green { sector = 2 + (blue - red) / range }
        else { sector = 4 + (red - green) / range }
        return (sector * 60 + 360).truncatingRemainder(dividingBy: 360)
    }

    func lightness() -> Double {
        (max(red, green, blue) + min(red, green, blue)) / 2
    }

    func saturation() -> Double {
        let denominator = 1 - abs(2 * lightness() - 1)
        return denominator > 0.00001 ? chroma() / denominator : 0
    }

    func luminance() -> Double {
        func linear(_ channel: Double) -> Double {
            channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        return linear(red) * 0.2126 + linear(green) * 0.7152 + linear(blue) * 0.0722
    }

    func family() -> String {
        if chroma() < 0.09 { return "Neutral" }
        switch hue() {
        case 15..<42: return "Amber"
        case 42..<75: return "Yellow"
        case 75..<158: return "Green"
        case 158..<196: return "Teal"
        case 196..<258: return "Blue"
        case 258..<325: return "Violet"
        default: return "Red"
        }
    }

    func contrast(with other: Self) -> Double {
        let a = luminance(), b = other.luminance()
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    func distance(to other: Self) -> Double {
        sqrt(pow(red - other.red, 2) + pow(green - other.green, 2) + pow(blue - other.blue, 2)) / sqrt(3)
    }

    func inkLabel() -> String {
        contrast(with: Self(hex: "FFFFFF")) >= 4.5 ? "White lettering" : "Black lettering"
    }
}

enum PrismFocus: String, CaseIterable, Identifiable, Codable {
    case balanced = "All-round"
    case circuit = "Circuit"
    case touring = "Touring"
    case sprint = "Sprint"
    case handling = "Autocross"
    case showcase = "Show floor"
    case value = "Economy"
    case client = "Client brief"

    var id: String { rawValue }

    func score(_ draft: PrismDraft, bench: PrismBench) -> Double {
        let s = bench.stats(draft)
        let power = PrismAxis.power.normalized(s), grip = Double(s.grip), turn = Double(s.handling), style = Double(s.style)
        switch self {
        case .balanced: return (power + grip + turn + style) / 4 + min(power, grip, turn, style) * 0.5
        case .circuit: return circuitPace(s, circuit: AlloyCatalog.circuits[0])
        case .touring: return (power + grip + turn) / 3 - abs(grip - turn) * 0.55
        case .sprint: return power * 0.8 + grip * 0.27 + turn * 0.03
        case .handling: return min(grip, turn) * 0.65 + turn * 0.35 + grip * 0.12
        case .showcase: return style + Double(draft.equippedCount()) * 1.7
        case .value: return (power + grip + turn + style) * 0.34 - Double(bench.total(draft)) / 240
        case .client:
            guard let order = bench.order else { return (power + turn + grip + style) / 4 }
            let metric = Double(s.value(for: order.requiredCategory))
            let completion = min(metric / Double(max(1, order.target)), 1)
            return completion * 140 + (bench.meetsOrder(draft) ? 70 : 0) - Double(bench.total(draft)) / 200
        }
    }

    private func circuitPace(_ stats: AlloyStats, circuit: AlloyCircuit) -> Double {
        let time = AlloyTelemetry.lapTime(on: circuit, stats: stats, precision: 0.8)
        return circuit.lengthKM / time * 3600
    }

    func describes() -> String {
        switch self {
        case .balanced: "Raise all four ratings, with extra weight on the weakest one."
        case .circuit: "Maximize average speed on Foundry Loop at 80% shift precision."
        case .touring: "Balance grip and handling while preserving engine response."
        case .sprint: "Favor power delivery, then traction."
        case .handling: "Bring grip and handling up together for technical corners."
        case .showcase: "Favor visual impact and a coordinated multi-part specification."
        case .value: "Balance improvements in all four ratings against the purchase cost."
        case .client: "Meet the active client's exact requirement, then minimize the invoice."
        }
    }
}

import Foundation

enum AlloyCategory: String, CaseIterable, Identifiable, Codable {
    case engine, suspension, wheels, body, paint

    var id: String { rawValue }

    var title: String {
        switch self {
        case .engine: "Engine"
        case .suspension: "Suspension"
        case .wheels: "Wheels"
        case .body: "Body"
        case .paint: "Paint"
        }
    }

    var metric: String {
        switch self {
        case .engine: "power"
        case .suspension: "handling"
        case .wheels: "grip"
        case .body, .paint: "style"
        }
    }

    func measurement(_ value: Int) -> String {
        self == .engine ? "\(value) hp" : "\(value) \(metric)"
    }
}

struct AlloyStats: Codable, Equatable, Hashable {
    var power: Int
    var grip: Int
    var handling: Int
    var style: Int

    func combining(_ other: Self) -> Self {
        Self(power: power + other.power, grip: grip + other.grip, handling: handling + other.handling, style: style + other.style)
    }

    func value(for category: AlloyCategory) -> Int {
        switch category {
        case .engine: power
        case .suspension: handling
        case .wheels: grip
        case .paint, .body: style
        }
    }
}

struct AlloyCar: Identifiable, Hashable {
    let id: String
    let name: String
    let detail: String
    let year: Int
    let bodyStyle: String
    let paintHex: String
    let price: Int
    let stats: AlloyStats
}

struct AlloyPart: Identifiable, Hashable {
    let id: String
    let name: String
    let detail: String
    let category: AlloyCategory
    let price: Int
    let paintHex: String?
    let stats: AlloyStats
}

struct AlloyCustomer {
    let id: String
    let name: String
    let trade: String
    let district: String
    let interest: String
}

struct AlloyOrder: Identifiable, Hashable {
    let id: String
    let name: String
    let detail: String
    let client: String
    let carID: String
    let reward: Int
    let requiredCategory: AlloyCategory
    let target: Int
    let reputation: Int
}

struct AlloyCircuit: Identifiable, Hashable {
    let id: String
    let name: String
    let detail: String
    let lengthKM: Double
    let corners: Int
    let traction: Double
}

struct AlloyRace: Identifiable, Hashable {
    let id: String
    let name: String
    let detail: String
    let circuitID: String
    let reward: Int
    let targetTime: Double
    let reputation: Int
}

struct AlloyShow: Identifiable, Hashable {
    let id: String
    let name: String
    let detail: String
    let reward: Int
    let targetStyle: Int
    let category: AlloyCategory
    let reputation: Int
}

enum AlloyFacility: String, Codable, Hashable {
    case lift, supply, telemetry, studio
}

struct AlloyUpgrade: Identifiable, Hashable {
    let id: String
    let name: String
    let detail: String
    let price: Int
    let level: Int
    let facility: AlloyFacility
}

struct AlloyProject: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let carID: String
    let isClient: Bool
    var installed: [String: String] = [:]
    var inventory: Set<String> = []
    var tested: Bool = false
    var bestLap: [String: Double] = [:]

    func installedID(for category: AlloyCategory) -> String? {
        installed[category.rawValue]
    }

    mutating func fit(_ part: AlloyPart) {
        inventory.insert(part.id)
        installed[part.category.rawValue] = part.id
        tested = false
    }

    mutating func recordLap(on circuit: AlloyCircuit, time: Double) {
        bestLap[circuit.id] = min(bestLap[circuit.id] ?? time, time)
        tested = true
    }
}

struct AlloyEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    let title: String
    let detail: String
    let date: Date
}

struct AlloyAction {
    let success: Bool
    let message: String

    static func complete(_ message: String) -> Self {
        Self(success: true, message: message)
    }

    static func declined(_ message: String) -> Self {
        Self(success: false, message: message)
    }
}

struct AlloyRun: Identifiable, Hashable {
    var id = UUID()
    let title: String
    let detail: String
    let time: Double
    let reward: Int
    let won: Bool
    let score: Int

    static func unavailable(_ detail: String) -> Self {
        Self(title: "Entry unavailable", detail: detail, time: 0, reward: 0, won: false, score: 0)
    }
}

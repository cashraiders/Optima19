import Foundation

enum CamberCareerDivision: String, CaseIterable, Identifiable {
    case collection = "Collection"
    case engineering = "Engineering"
    case clients = "Client service"
    case circuits = "Proving ground"
    case competition = "Competition"
    case exhibitions = "Exhibitions"
    case finance = "Trading"
    case facilities = "Facilities"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .collection: "car.2"
        case .engineering: "wrench.and.screwdriver"
        case .clients: "list.clipboard"
        case .circuits: "point.topleft.down.curvedto.point.bottomright.up"
        case .competition: "flag.checkered"
        case .exhibitions: "rosette"
        case .finance: "chart.bar"
        case .facilities: "building.2"
        }
    }
}

struct CamberCareerObjective: Identifiable {
    let id: String
    let division: CamberCareerDivision
    let name: String
    let instruction: String
    let tier: Int
    let evaluate: (CamberCareerEvidence) -> [CamberQualification]

    var reward: Int { 150 + tier * tier * 45 }
    var reputation: Int { tier + 1 }
    var claimKey: String { "career/" + id }

    func report(in evidence: CamberCareerEvidence) -> CamberObjectiveReport {
        CamberObjectiveReport(objective: self, requirements: evaluate(evidence), claimed: evidence.book.claims.contains(claimKey))
    }

    func matches(_ text: String) -> Bool {
        text.isEmpty || name.localizedCaseInsensitiveContains(text) ||
            instruction.localizedCaseInsensitiveContains(text) || division.rawValue.localizedCaseInsensitiveContains(text)
    }
}

struct CamberObjectiveReport: Identifiable {
    let objective: CamberCareerObjective
    let requirements: [CamberQualification]
    let claimed: Bool
    var id: String { objective.id }
    var ready: Bool { !claimed && !requirements.isEmpty && requirements.allSatisfy(\.passed) }
    var fraction: Double {
        claimed ? 1 : requirements.reduce(0) { $0 + $1.fraction } / Double(max(1, requirements.count))
    }
    var status: String { claimed ? "Awarded" : ready ? "Ready to claim" : "In progress" }
}

extension AlloyGarageStore {
    func careerReport(for objective: CamberCareerObjective) -> CamberObjectiveReport {
        objective.report(in: CamberCareerEvidence(careerLedger))
    }

    @discardableResult
    func collectCareerAward(_ id: String) -> AlloyAction {
        guard let objective = CamberObjectiveBook.byID[id] else { return .declined("This objective is unavailable.") }
        let status = careerReport(for: objective)
        guard !status.claimed else { return .declined("This award was already collected.") }
        guard status.ready else { return .declined("Complete each requirement to collect the award.") }
        let paid = claimWorkshopMilestone(objective.claimKey, title: objective.name, credits: objective.reward, reputation: objective.reputation)
        return paid ? .complete("\(objective.reward) credits and \(objective.reputation) reputation awarded.")
            : .declined("This award was already collected.")
    }
}

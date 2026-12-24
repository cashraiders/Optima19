import Foundation

@main
struct CamberCareerVerification {
    @MainActor static func main() throws {
        let suite = "camber.career.verify." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let base = AlloyGarageStore(defaults: defaults)
        let starter = base.activeProject
        let engine = base.parts(for: .engine)[1]
        let paint = base.parts(for: .paint)[2]
        let choices: [AlloyCategory: String] = [.engine: engine.id, .paint: paint.id]
        let price = base.price(for: engine) + base.price(for: paint)
        precondition(!base.fitBlueprint(choices, projectID: UUID(), budget: 12000).success)
        precondition(!base.fitBlueprint(choices, projectID: starter.id, budget: price - 1).success)
        precondition(!base.fitBlueprint([.engine: engine.id, .paint: engine.id], projectID: starter.id, budget: 12000).success)
        precondition(base.activeProject == starter && base.credits == 12500)
        precondition(base.fitBlueprint(choices, projectID: starter.id, budget: price).success)
        precondition(base.credits == 12500 - price && base.activeProject.installed.count == 2)
        precondition(base.careerBook.count("blueprints") == 1)
        precondition(base.fitBlueprint(choices, projectID: starter.id, budget: 0).success)
        precondition(base.careerBook.count("blueprints") == 1 && base.careerBook.turnover(.parts) == price)
        let goalID = "first-timing-slip"
        let goal = CamberObjectiveBook.byID[goalID]!
        precondition(!base.collectCareerAward(goalID).success)
        base.pinCareerObjective(goalID)
        let track = base.circuits[0]
        let first = base.runTrack(track, shifts: [0.2, 0.6, 0.4, 0.8])
        let second = base.runTrack(track, shifts: [0.9, 0.8, 1, 0.9])
        _ = base.runTrack(base.circuits[1], shifts: [0.9, 0.8, 0.95, 1])
        precondition(base.careerReport(for: goal).ready)
        let before = base.credits
        precondition(base.collectCareerAward(goalID).success && base.credits == before + goal.reward)
        precondition(!base.collectCareerAward(goalID).success)
        let recovered = AlloyGarageStore(defaults: defaults)
        precondition(recovered.careerReport(for: goal).claimed && !recovered.collectCareerAward(goalID).success)
        precondition(recovered.careerBook.pinned == goalID)
        precondition(!recovered.claimWorkshopMilestone(goal.claimKey, title: goal.name, credits: goal.reward, reputation: goal.reputation))
        let book = recovered.careerBook
        precondition(book.openingBalance + book.totalIncome() - book.totalCosts() == recovered.credits)
        let report = CamberCashReport(book: book, range: .week)
        precondition(report.days.count == 7 && report.transactionCount() == 5)
        precondition(report.income() == book.totalIncome() && report.expenditure() == price)
        precondition(report.lines(account: .awards, text: "timing slip").count == 1)
        precondition(report.accountsByVolume().contains(.parts) && report.activeDays() == 1)
        let notebook = recovered.careerLedger.lapNotebook!
        let selected = notebook.traces[1], original = notebook.traces[2]
        precondition(selected.id == second.id && original.id == first.id)
        precondition(notebook.earlierReference(for: selected)?.id == first.id && notebook.venues().count == 2)
        precondition(notebook.fastest(on: track.id)?.id == second.id)
        precondition(notebook.latestImprovement()?.id == second.id)
        precondition(CamberLapComparison(notebook.traces[0], selected) == nil)
        let comparison = CamberLapComparison(original, selected)!
        precondition(comparison.lapDelta < 0 && comparison.speedDelta > 0 && comparison.shiftDelta > 0)
        precondition(comparison.gateDeltas() == [70, 20, 60, 10] && comparison.setupContribution() == 0)
        precondition(Set(CamberObjectiveBook.all.map(\.id)).count == CamberObjectiveBook.all.count)
        let evidence = CamberCareerEvidence(recovered.careerLedger)
        for objective in CamberObjectiveBook.all {
            let measures = objective.evaluate(evidence)
            precondition(!measures.isEmpty && Set(measures.map(\.title)).count == measures.count)
            precondition(measures.allSatisfy { $0.target > 0 && $0.value >= 0 })
        }
        try verifyLegacy(recovered.careerLedger, defaults: defaults)
        print("Verified atomic blueprint fitting, career claims, cashbook reconciliation, comparable lap traces and legacy saves.")
    }

    @MainActor static func verifyLegacy(_ ledger: AlloyLedger, defaults: UserDefaults) throws {
        let full = try JSONEncoder().encode(ledger)
        var legacy = try JSONSerialization.jsonObject(with: full) as! [String: Any]
        legacy.removeValue(forKey: "careerArchive")
        legacy.removeValue(forKey: "lapNotebook")
        defaults.set(try JSONSerialization.data(withJSONObject: legacy), forKey: AlloyVault.key)
        let restored = AlloyGarageStore(defaults: defaults)
        precondition(restored.credits == ledger.credits && restored.projects == ledger.projects)
        precondition(restored.careerBook.openingBalance == ledger.credits && restored.careerBook.transactions.isEmpty)
        let project = restored.activeProject
        let part = restored.parts(for: .body)[1]
        precondition(restored.fitBlueprint([.body: part.id], projectID: project.id, budget: part.price).success)
        let book = restored.careerBook
        precondition(book.openingBalance + book.totalIncome() - book.totalCosts() == restored.credits)
    }
}

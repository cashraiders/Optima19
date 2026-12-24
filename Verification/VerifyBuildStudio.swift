import Foundation

@main
struct PrismStudioVerification {
    @MainActor static func main() async {
        let suite = "camber.studio.probe." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let garage = AlloyGarageStore(defaults: defaults)
        let bench = PrismBench.capture(garage)
        verifyCatalog(bench)
        verifyTradeStudy(bench)
        verifyForecast(bench, garage)
        let choice = await verifySearch(bench)
        verifyArchive(bench, choice, defaults)
        verifyInstallation(garage, bench, choice)
        print("Build studio passed. Verified 72 briefs on every chassis, budgets, locks, scoring, trade-offs, blueprints, fitting and awards.")
    }

    static func verifyCatalog(_ original: PrismBench) {
        precondition(PrismBriefBook.all.count == 72 && PrismBriefBook.index.count == 72)
        for car in AlloyCatalog.cars {
            let project = AlloyProject(id: UUID(), name: car.name, carID: car.id, isClient: false)
            let bench = PrismBench(project: project, chassis: car, fitted: .factory(), prices: [:],
                                   funds: 12000, studioLevel: 0, order: nil)
            for brief in PrismBriefBook.all {
                let inspection = PrismInspection(brief.reference, on: bench)
                for reading in brief.inspect(inspection) {
                    precondition(reading.met, "Reference failed: \(car.name) / \(brief.title) / \(reading.name) / \(reading.current) vs \(reading.target)")
                }
                precondition(brief.progress(inspection) == 1 && brief.reference.verified())
                precondition(brief.certified(inspection) && !brief.certified(.init(.factory(), on: bench)))
            }
        }
        let white = PrismPigment(hex: "FFFFFF"), black = PrismPigment(hex: "000000")
        precondition(abs(white.contrast(with: black) - 21) < 0.0001)
        precondition(white.saturation() == 0 && black.hue() == 0 && white.distance(to: black) == 1)
        precondition(PrismDraft.factory().changed(from: original.fitted).isEmpty)
    }

    static func verifyTradeStudy(_ bench: PrismBench) {
        let query = PrismShopQuery(draft: bench.fitted, bench: bench, category: .engine, focus: .sprint, budget: 1200)
        let study = PrismTradeStudy(query: query, measure: .power, circuit: AlloyCatalog.circuits[0])
        precondition(study.points.count == 26 && !study.frontier.isEmpty)
        let chosen = study.strongestWithinBudget()!
        precondition(chosen.invoice <= 1200)
        precondition(study.points.filter { $0.invoice <= 1200 }.allSatisfy { $0.utility <= chosen.utility })
        for point in study.frontier { precondition(!study.points.contains { $0.dominates(point) }) }
        let plan = bench.fitted.replacing(chosen.part)
        let compare = PrismComparison(a: .factory(), b: plan, bench: bench)
        precondition(compare.difference(.power) == chosen.part.stats.power && compare.invoiceDifference() == chosen.invoice)
        let invoice = PrismInvoice(draft: plan, bench: bench)
        precondition(invoice.costShare(.engine) == 1 && invoice.cheaperSwap(in: .engine, focus: .sprint) != nil)
        precondition(query.results(search: "turbo", ownedOnly: false, withinBudget: true, sort: .utility).allSatisfy { query.fitsBudget($0) })
    }

    @MainActor static func verifyForecast(_ bench: PrismBench, _ garage: AlloyGarageStore) {
        let draft = PrismBriefBook.all[0].reference
        let forecast = PrismForecast(draft: draft, bench: bench)
        for circuit in AlloyCatalog.circuits {
            precondition(forecast.sensitivity(circuit) > 0 && forecast.improvement(circuit, precision: 0.8) >= 0)
        }
        for race in garage.availableRaces {
            if let required = forecast.threshold(for: race), let circuit = AlloyCatalog.circuitIndex[race.circuitID] {
                precondition(forecast.lap(circuit, precision: required) <= race.targetTime)
            }
        }
        for show in forecast.showEstimates(garage.availableShows) {
            precondition(show.score == AlloyTelemetry.showScore(show.show, project: draft.applying(to: bench.project), studio: 0))
        }
    }

    static func verifySearch(_ bench: PrismBench) async -> PrismDraft {
        let brief = PrismBriefBook.all[0]
        let request = PrismRequest(bench: bench, original: bench.fitted, budget: brief.cap, focus: brief.focus, brief: brief, locked: [.paint])
        guard let chosen = await PrismSearch.suggest(request) else { fatalError("Missing feasible plan") }
        precondition(brief.certified(.init(chosen, on: bench)) && bench.total(chosen) <= brief.cap && !chosen.aftermarket(.paint))
        let over = PrismRequest(bench: bench, original: chosen, budget: 0, focus: .value, brief: nil, locked: [.engine])
        let unavailable = await PrismSearch.suggest(over)
        precondition(unavailable == nil)
        let zero = PrismRequest(bench: bench, original: chosen, budget: 0, focus: .showcase, brief: nil, locked: [])
        let free = await PrismSearch.suggest(zero)
        precondition(free == PrismDraft.factory())
        let sweep = PrismBudgetSweep(request: request)
        let limits = sweep.limits()
        precondition(limits == Array(Set(limits)).sorted() && limits.first == 0 && limits.contains(brief.cap))
        let trial = await sweep.evaluate(brief.cap)
        precondition(trial.passes(brief) && trial.remaining()! >= 0 && trial.efficiency() != nil)
        return chosen
    }

    @MainActor static func verifyArchive(_ bench: PrismBench, _ choice: PrismDraft, _ defaults: UserDefaults) {
        let library = PrismLibrary(defaults: defaults)
        var file = library.workbench(on: bench)
        file.write(choice, to: .a); file.copyActive(); file.toggleLock(.engine)
        file.chooseBrief(PrismBriefBook.all[0], funds: bench.funds)
        library.update(file, for: bench.project.id)
        precondition(!library.save(" ", draft: choice, chassis: bench.chassis).success)
        precondition(library.save("  First prototype  ", draft: choice, chassis: bench.chassis).success)
        let other = PrismLibrary(defaults: defaults)
        precondition(other.workbench(on: bench) == file)
        let saved = other.book(matching: "prototype")
        precondition(saved.count == 1 && saved[0].draft == choice && saved[0].name == "First prototype")
        other.remove(saved[0]); precondition(other.book(matching: "").isEmpty)
    }

    @MainActor static func verifyInstallation(_ garage: AlloyGarageStore, _ bench: PrismBench, _ choice: PrismDraft) {
        let amount = bench.total(choice), before = garage.credits
        precondition(!garage.fitBlueprint(choice.choices, projectID: UUID(), budget: amount).success)
        precondition(!garage.fitBlueprint(choice.choices, projectID: bench.project.id, budget: amount - 1).success)
        precondition(garage.credits == before && PrismDraft.fitted(to: garage.activeProject) == bench.fitted)
        precondition(garage.fitBlueprint(choice.choices, projectID: bench.project.id, budget: amount).success)
        precondition(garage.credits == before - amount && PrismDraft.fitted(to: garage.activeProject) == choice)
        precondition(PrismBench.capture(garage).total(choice) == 0)
        let brief = PrismBriefBook.all[0]
        precondition(garage.claimWorkshopMilestone(brief.milestoneID(), title: brief.title, credits: brief.award(), reputation: brief.reputation()))
        precondition(!garage.claimWorkshopMilestone(brief.milestoneID(), title: brief.title, credits: brief.award(), reputation: brief.reputation()))
    }
}

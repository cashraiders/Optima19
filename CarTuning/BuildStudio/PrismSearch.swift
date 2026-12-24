import Foundation

struct PrismRequest {
    let bench: PrismBench
    let original: PrismDraft
    let budget: Int
    let focus: PrismFocus
    let brief: PrismBrief?
    let locked: Set<AlloyCategory>

    func ceiling() -> Int { max(0, min(budget, bench.funds)) }

    func lockedBaseline() -> PrismDraft {
        preservingLocks(in: .factory())
    }

    func preservingLocks(in draft: PrismDraft) -> PrismDraft {
        locked.reduce(draft) { $0.replacing(original.part(in: $1)) }
    }

    func affordable(_ draft: PrismDraft) -> Bool {
        bench.total(draft) <= ceiling()
    }

    func searchOrder() -> [AlloyCategory] {
        let priority: [AlloyCategory]
        switch focus {
        case .client: priority = bench.order.map { [$0.requiredCategory] } ?? []
        case .sprint: priority = [.engine, .wheels]
        case .handling, .touring: priority = [.suspension, .wheels]
        case .showcase: priority = [.body, .paint]
        default: priority = []
        }
        let remaining = AlloyCategory.allCases.filter { !priority.contains($0) }
        return (priority + remaining).filter { !locked.contains($0) }
    }

    func candidateSeeds() -> [PrismDraft] {
        var seeds = [original, lockedBaseline(), preservingLocks(in: bench.fitted)]
        if let brief { seeds.append(preservingLocks(in: brief.reference)) }
        return seeds.filter(affordable)
    }

    func assess(_ draft: PrismDraft) -> PrismCandidate {
        let inspection = PrismInspection(draft, on: bench)
        let progress = brief?.progress(inspection) ?? 1
        let score = focus.score(draft, bench: bench)
        return PrismCandidate(draft: draft, cost: bench.total(draft), progress: progress, quality: score)
    }
}

struct PrismCandidate {
    let draft: PrismDraft
    let cost: Int
    let progress: Double
    let quality: Double

    func outranks(_ other: Self) -> Bool {
        if progress != other.progress { return progress > other.progress }
        if quality != other.quality { return quality > other.quality }
        if cost != other.cost { return cost < other.cost }
        return draft.fingerprint() < other.draft.fingerprint()
    }
}

enum PrismSearch {
    static func suggest(_ request: PrismRequest) async -> PrismDraft? {
        let baseline = request.lockedBaseline()
        guard request.affordable(baseline) else { return nil }
        var frontier = [request.assess(baseline)]
        var finalist = bestSeed(request)
        for category in request.searchOrder() {
            if Task.isCancelled { return nil }
            let candidates = await expand(frontier, with: category, request: request)
            guard !Task.isCancelled else { return nil }
            frontier = diversityBeam(candidates, ceiling: request.ceiling())
            if let leader = frontier.first, finalist.map({ leader.outranks($0) }) ?? true { finalist = leader }
        }
        return finalist?.draft
    }

    private static func bestSeed(_ request: PrismRequest) -> PrismCandidate? {
        request.candidateSeeds().map { request.assess($0) }.sorted { $0.outranks($1) }.first
    }

    private static func expand(_ frontier: [PrismCandidate], with category: AlloyCategory, request: PrismRequest) async -> [PrismCandidate] {
        let choices = AlloyCatalog.options(in: category)
        var result: [PrismCandidate] = []
        for (index, parent) in frontier.enumerated() {
            if index.isMultiple(of: 4) {
                await Task.yield()
                if Task.isCancelled { return [] }
            }
            let previous = request.bench.quote(parent.draft.part(in: category))
            for part in choices where parent.cost - previous + request.bench.quote(part) <= request.ceiling() {
                result.append(request.assess(parent.draft.replacing(part)))
            }
        }
        return result
    }

    private static func diversityBeam(_ values: [PrismCandidate], ceiling: Int) -> [PrismCandidate] {
        let ordered = values.sorted { $0.outranks($1) }
        var result = Array(ordered.prefix(12))
        var seen = Set(result.map(\.draft))
        var buckets: [Int: Int] = [:]
        let width = max(1, ceiling / 10 + 1)
        for candidate in ordered {
            let band = candidate.cost / width
            guard buckets[band, default: 0] < 2, seen.insert(candidate.draft).inserted else { continue }
            result.append(candidate)
            buckets[band, default: 0] += 1
        }
        return result
    }
}

struct PrismBudgetCase: Identifiable {
    let cap: Int
    let plan: PrismDraft?
    let bench: PrismBench
    let focus: PrismFocus
    var id: Int { cap }

    func invoice() -> Int? { plan.map { bench.total($0) } }

    func efficiency() -> Double? {
        guard let plan, let amount = invoice(), amount > 0 else { return nil }
        return (focus.score(plan, bench: bench) - focus.score(.factory(), bench: bench)) * 1000 / Double(amount)
    }

    func remaining() -> Int? { invoice().map { cap - $0 } }

    func passes(_ brief: PrismBrief) -> Bool {
        guard let plan else { return false }
        return brief.certified(.init(plan, on: bench))
    }

    func changedSystems(from other: Self?) -> String {
        guard let old = other?.plan, let plan else { return "" }
        let systems = plan.changed(from: old)
        return systems.isEmpty ? "Same selection as previous budget." : "Changed: " + systems.map(\.title).joined(separator: ", ")
    }
}

struct PrismBudgetSweep {
    let request: PrismRequest

    func limits() -> [Int] {
        let funds = max(0, request.bench.funds), base = request.ceiling()
        let next = base + min(funds - base, max(500, base / 2))
        return Array(Set([0, base / 2, base, next])).sorted()
    }

    func at(_ limit: Int) -> PrismRequest {
        PrismRequest(bench: request.bench, original: request.original, budget: limit, focus: request.focus,
                     brief: request.brief, locked: request.locked)
    }

    func evaluate(_ limit: Int) async -> PrismBudgetCase {
        let plan = await PrismSearch.suggest(at(limit))
        return PrismBudgetCase(cap: limit, plan: plan, bench: request.bench, focus: request.focus)
    }
}

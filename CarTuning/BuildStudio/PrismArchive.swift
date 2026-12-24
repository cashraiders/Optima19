import Foundation
import Combine

enum PrismSlot: String, Codable, CaseIterable, Identifiable {
    case a = "A", b = "B"
    var id: String { rawValue }
    func counterpart() -> Self { self == .a ? .b : .a }
}

struct PrismWorkbenchFile: Codable, Equatable {
    var a: PrismDraft
    var b: PrismDraft
    var active: PrismSlot
    var budget: Int
    var focus: PrismFocus
    var locks: Set<AlloyCategory>
    var briefID: String?

    static func open(on bench: PrismBench) -> Self {
        .init(a: bench.fitted, b: bench.fitted, active: .a, budget: min(5000, bench.funds),
              focus: .balanced, locks: [], briefID: nil)
    }

    func draft(_ slot: PrismSlot) -> PrismDraft { slot == .a ? a : b }

    mutating func write(_ draft: PrismDraft, to slot: PrismSlot) {
        if slot == .a { a = draft } else { b = draft }
    }

    mutating func copyActive() { write(draft(active), to: active.counterpart()) }

    mutating func toggleLock(_ category: AlloyCategory) {
        if locks.contains(category) { locks.remove(category) } else { locks.insert(category) }
    }

    func activeBrief() -> PrismBrief? { briefID.flatMap { PrismBriefBook.index[$0] } }

    mutating func chooseBrief(_ brief: PrismBrief, funds: Int) {
        briefID = brief.id
        budget = min(funds, brief.cap)
        focus = brief.focus
    }

    func searchRequest(_ bench: PrismBench) -> PrismRequest {
        .init(bench: bench, original: draft(active), budget: budget, focus: focus, brief: activeBrief(), locked: locks)
    }

    func sanitized(for bench: PrismBench) -> Self {
        var result = self
        if !a.verified() { result.a = bench.fitted }
        if !b.verified() { result.b = bench.fitted }
        result.budget = max(0, budget)
        if activeBrief() == nil { result.briefID = nil }
        if focus == .client && bench.order == nil { result.focus = .balanced }
        return result
    }
}

struct PrismBlueprint: Codable, Identifiable {
    let id: UUID
    let name: String
    let saved: Date
    let carID: String
    let draft: PrismDraft

    func matches(_ text: String) -> Bool {
        name.localizedCaseInsensitiveContains(text) || modelName().localizedCaseInsensitiveContains(text)
    }

    func modelName() -> String { AlloyCatalog.carIndex[carID]?.name ?? "Archived chassis" }
}

struct PrismLibraryFile: Codable {
    var projects: [UUID: PrismWorkbenchFile] = [:]
    var plans: [PrismBlueprint] = []
    var certificates: [String: Date] = [:]
}

@MainActor
final class PrismLibrary: ObservableObject {
    @Published private var state: PrismLibraryFile
    private let defaults: UserDefaults
    private static let key = "camber.studio.workbenches.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.key),
           let file = try? JSONDecoder().decode(PrismLibraryFile.self, from: data) {
            state = file
        } else { state = PrismLibraryFile() }
    }

    func workbench(on bench: PrismBench) -> PrismWorkbenchFile {
        state.projects[bench.project.id]?.sanitized(for: bench) ?? .open(on: bench)
    }

    func update(_ file: PrismWorkbenchFile, for project: UUID) {
        state.projects[project] = file
        persist()
    }

    func book(matching search: String) -> [PrismBlueprint] {
        let trimmed = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return state.plans.filter { $0.draft.verified() && (trimmed.isEmpty || $0.matches(trimmed)) }
    }

    func save(_ name: String, draft: PrismDraft, chassis: AlloyCar) -> AlloyAction {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (1...40).contains(trimmed.count) else { return .declined("Use a blueprint name of 1–40 characters.") }
        guard draft.verified() else { return .declined("Select valid components in all five systems.") }
        let item = PrismBlueprint(id: UUID(), name: trimmed, saved: Date(), carID: chassis.id, draft: draft)
        state.plans.insert(item, at: 0)
        persist()
        return .complete("Saved \(trimmed) to your blueprint library.")
    }

    func remove(_ plan: PrismBlueprint) {
        state.plans.removeAll { $0.id == plan.id }
        persist()
    }

    func certified(_ brief: PrismBrief) -> Bool { state.certificates[brief.id] != nil }

    func stamp(_ brief: PrismBrief) {
        if !certified(brief) {
            state.certificates[brief.id] = Date()
            persist()
        }
    }

    func count(in series: PrismSeries) -> Int {
        PrismBriefBook.all.filter { $0.series == series && certified($0) }.count
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(state) { defaults.set(data, forKey: Self.key) }
    }
}

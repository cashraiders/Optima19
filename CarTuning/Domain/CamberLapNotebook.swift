import Foundation

struct CamberLapTrace: Identifiable, Codable, Hashable {
    let id: UUID
    let recorded: Date
    let projectID: UUID
    let vehicle: String
    let circuitID: String
    let event: String
    let seconds: Double
    let length: Double
    let startingSpec: AlloyStats
    let shifts: [Int]

    init(run: AlloyRun, project: AlloyProject, circuit: AlloyCircuit, race: AlloyRace?, shifts: [Double], at date: Date = Date()) {
        id = run.id
        recorded = date
        projectID = project.id
        vehicle = project.name
        circuitID = circuit.id
        event = race?.name ?? "Test session"
        seconds = run.time
        length = circuit.lengthKM
        startingSpec = AlloyCatalog.stats(for: project)
        self.shifts = shifts.map { Int((min(1, max(0, $0)) * 100).rounded()) }
    }

    func meanSpeed() -> Double { seconds > 0 ? 3600 * length / seconds : 0 }

    func meanPrecision() -> Double {
        guard !shifts.isEmpty else { return 0 }
        return Double(shifts.reduce(0, +)) / Double(shifts.count)
    }

    func smoothness() -> Double {
        guard shifts.count > 1 else { return 0 }
        let mean = meanPrecision()
        let variance = shifts.reduce(0.0) { $0 + pow(Double($1) - mean, 2) } / Double(shifts.count)
        return sqrt(variance)
    }

    func weakestGate() -> Int? { shifts.indices.min { shifts[$0] < shifts[$1] } }
    func strongestGate() -> Int? { shifts.indices.max { shifts[$0] < shifts[$1] } }

    func circuitName() -> String { AlloyCatalog.circuitIndex[circuitID]?.name ?? circuitID }

    func theoreticalBest() -> Double? {
        guard let circuit = AlloyCatalog.circuitIndex[circuitID] else { return nil }
        return AlloyTelemetry.lapTime(on: circuit, stats: startingSpec, precision: 1)
    }

    func availableGain() -> Double? { theoreticalBest().map { max(0, seconds - $0) } }

    func searchable(_ text: String) -> Bool {
        text.isEmpty || vehicle.localizedCaseInsensitiveContains(text) ||
            event.localizedCaseInsensitiveContains(text) || circuitName().localizedCaseInsensitiveContains(text)
    }
}

struct CamberLapComparison {
    let reference: CamberLapTrace
    let selected: CamberLapTrace

    init?(_ reference: CamberLapTrace?, _ selected: CamberLapTrace) {
        guard let reference, reference.circuitID == selected.circuitID, reference.id != selected.id else { return nil }
        self.reference = reference
        self.selected = selected
    }

    var lapDelta: Double { selected.seconds - reference.seconds }
    var speedDelta: Double { selected.meanSpeed() - reference.meanSpeed() }
    var shiftDelta: Double { selected.meanPrecision() - reference.meanPrecision() }

    func gateDeltas() -> [Int] {
        zip(reference.shifts, selected.shifts).map { $1 - $0 }
    }

    func specChanges() -> [(String, Int)] {
        let a = reference.startingSpec, b = selected.startingSpec
        return [("Power", b.power - a.power), ("Grip", b.grip - a.grip),
                ("Handling", b.handling - a.handling), ("Style", b.style - a.style)]
    }

    func setupContribution() -> Double? {
        guard let circuit = AlloyCatalog.circuitIndex[selected.circuitID] else { return nil }
        let quality = reference.meanPrecision() / 100
        return AlloyTelemetry.lapTime(on: circuit, stats: selected.startingSpec, precision: quality) -
            AlloyTelemetry.lapTime(on: circuit, stats: reference.startingSpec, precision: quality)
    }
}

struct CamberLapNotebook: Codable {
    var traces: [CamberLapTrace] = []

    mutating func append(_ trace: CamberLapTrace) {
        traces.insert(trace, at: 0)
        if traces.count > 120 { traces.removeLast(traces.count - 120) }
    }

    func venues() -> [AlloyCircuit] {
        let ids = Set(traces.map(\.circuitID))
        return AlloyCatalog.circuits.filter { ids.contains($0.id) }.sorted { $0.name < $1.name }
    }

    func laps(circuitID: String?, query: String) -> [CamberLapTrace] {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return traces.filter { (circuitID == nil || $0.circuitID == circuitID) && $0.searchable(text) }
    }

    func comparable(to trace: CamberLapTrace) -> [CamberLapTrace] {
        traces.filter { $0.circuitID == trace.circuitID && $0.id != trace.id }
    }

    func earlierReference(for trace: CamberLapTrace) -> CamberLapTrace? {
        guard let index = traces.firstIndex(where: { $0.id == trace.id }) else { return nil }
        return traces.dropFirst(index + 1).first { $0.circuitID == trace.circuitID && $0.projectID == trace.projectID }
            ?? traces.dropFirst(index + 1).first { $0.circuitID == trace.circuitID }
    }

    func fastest(on circuitID: String) -> CamberLapTrace? {
        traces.filter { $0.circuitID == circuitID }.min { $0.seconds < $1.seconds }
    }

    func latestImprovement() -> CamberLapTrace? {
        var bestTimes: [String: Double] = [:]
        var latest: CamberLapTrace?
        for lap in traces.reversed() {
            let key = lap.projectID.uuidString + "/" + lap.circuitID
            let previous = bestTimes[key]
            if let previous, lap.seconds < previous { latest = lap }
            bestTimes[key] = min(previous ?? lap.seconds, lap.seconds)
        }
        return latest
    }
}

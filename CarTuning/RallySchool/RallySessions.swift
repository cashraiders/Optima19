import Foundation

extension CamberRallyGate {
    func timingAdvice(_ move: CamberRallyMove, _ state: CamberRallyGateState) -> String {
        if timingBand(state).contains(move.marker) { return "Input and marker both landed in the working window." }
        return move.marker < idealMarker(state)
            ? "Setup was on target. Commit closer to the upper edge of the strip."
            : "Setup was on target. Commit lower on the timing strip."
    }
}

struct CamberRallyLesson: Identifiable {
    let id: String
    let name: String
    let focus: String
    let symbol: String
    let surface: CamberRallySurface
    let sky: CamberRallySky
    let gates: [any CamberRallyGate]

    func value(for tier: Int) -> Int { 90 * max(1, tier) + 32 * gates.count }
    func reputation(for tier: Int) -> Int { max(1, tier) + gates.count / 4 }
    func awardKey(_ tier: Int) -> String { "rally.\(id).tier.\(tier)" }
    func techniqueCount() -> Int { Set(gates.map { $0.input.rawValue }).count }
}

enum CamberRallySyllabus {
    static let lessons: [CamberRallyLesson] = [
        .init(id: "control", name: "Car control", focus: "Build pressure, rotate, then feed power back in.", symbol: "steeringwheel", surface: .tarmac, sky: .clear,
              gates: [CamberRallyThresholdGate(), CamberRallyHairpinGate(), CamberRallyExitGate()]),
        .init(id: "gravel", name: "Loose surface", focus: "Follow the swept line through ruts and a supported berm.", symbol: "circle.grid.3x3", surface: .gravel, sky: .clear,
              gates: [CamberRallyLaunchGate(), CamberRallyRutsGate(), CamberRallyBermGate(), CamberRallyUpshiftGate()]),
        .init(id: "weight", name: "Weight transfer", focus: "Carry the load across a compression and a change of direction.", symbol: "arrow.left.and.right", surface: .clay, sky: .clear,
              gates: [CamberRallyCrestGate(), CamberRallyCompressionGate(), CamberRallyTrailGate(), CamberRallyChicaneGate()]),
        .init(id: "wet", name: "Wet line", focus: "Read standing water and balance the front axle on mixed grip.", symbol: "cloud.drizzle", surface: .tarmac, sky: .drizzle,
              gates: [CamberRallyDeepWaterGate(), CamberRallySplitGate(), CamberRallyCamberGate(), CamberRallyExitGate()]),
        .init(id: "gears", name: "Ratio control", focus: "Use the gearbox to preserve traction uphill and downhill.", symbol: "gearshape.2", surface: .gravel, sky: .drizzle,
              gates: [CamberRallyLaunchGate(), CamberRallyUpshiftGate(), CamberRallyDescentGate(), CamberRallyDownshiftGate(), CamberRallyHairpinGate()]),
        .init(id: "placement", name: "Precision lines", focus: "Thread the bridge and link two opposing corners.", symbol: "point.topleft.down.curvedto.point.bottomright.up", surface: .clay, sky: .fog,
              gates: [CamberRallyBridgeGate(), CamberRallyCutGate(), CamberRallySwitchbackGate(), CamberRallyApexGate()]),
        .init(id: "rough", name: "Broken ground", focus: "Keep the tires following the surface over crests and washboards.", symbol: "waveform.path", surface: .gravel, sky: .fog,
              gates: [CamberRallyWashGate(), CamberRallyCrestGate(), CamberRallyCompressionGate(), CamberRallyRutsGate(), CamberRallyCutGate()]),
        .init(id: "winter", name: "Winter stage", focus: "Link a split-grip stop to a clean snowy hill start.", symbol: "snowflake", surface: .snow, sky: .frost,
              gates: [CamberRallySplitGate(), CamberRallyHairpinGate(), CamberRallyLaunchGate(), CamberRallySweepGate(), CamberRallyFinishGate()]),
        .init(id: "endurance", name: "Long stage", focus: "Build pace while managing heat through successive bends.", symbol: "thermometer.medium", surface: .tarmac, sky: .clear,
              gates: [CamberRallySweepGate(), CamberRallyChicaneGate(), CamberRallyHeatGate(), CamberRallyApexGate(), CamberRallyDescentGate(), CamberRallyFinishGate()]),
        .init(id: "assessment", name: "School final", focus: "Combine braking, surface reading and placement in one assessment.", symbol: "flag.checkered", surface: .clay, sky: .drizzle,
              gates: [CamberRallyThresholdGate(), CamberRallySwitchbackGate(), CamberRallyDeepWaterGate(), CamberRallyWashGate(), CamberRallyBridgeGate(), CamberRallyHeatGate(), CamberRallyFinishGate()])
    ]

    static func lesson(named id: String) -> CamberRallyLesson? { lessons.first { $0.id == id } }
}

struct CamberRallySplit: Identifiable, Codable, Equatable {
    let id: Int
    let gate: String
    let title: String
    let input: CamberRallyInput
    let setting: Double
    let target: Double
    let marker: Double
    let center: Double
    let band: Double
    let precision: Double
    let timing: Double
    let score: Int
    let seconds: Double
    let lost: Double
    let entrySpeed: Double
    let exitSpeed: Double
    let heat: Double
    let note: String

    func controlDifference() -> Int { Int(((setting - target) * 100).rounded()) }
    func markerDifference() -> Int { Int(((marker - center) * 100).rounded()) }
    func cleanMarker() -> Bool { abs(marker - center) <= band }
    func speedChange() -> Int { Int((exitSpeed - entrySpeed).rounded()) }
    func setupSummary() -> String { "\(CamberRallyMath.percentage(setting))% / \(CamberRallyMath.percentage(target))%" }
    func stripSummary() -> String { "\(CamberRallyMath.percentage(marker))% / \(CamberRallyMath.percentage(center))%" }
}

struct CamberRallyResult: Identifiable, Codable, Equatable {
    let id: UUID
    let lessonID: String
    let date: Date
    let conditions: CamberRallyConditions
    let splits: [CamberRallySplit]

    func score() -> Int {
        guard !splits.isEmpty else { return 0 }
        return Int((Double(splits.reduce(0) { $0 + $1.score }) / Double(splits.count)).rounded())
    }

    func elapsed() -> Double { splits.reduce(0) { $0 + $1.seconds } }
    func lostTime() -> Double { splits.reduce(0) { $0 + $1.lost } }
    func cleanGates() -> Int { splits.filter { $0.cleanMarker() }.count }
    func meanPrecision() -> Double { splits.reduce(0) { $0 + $1.precision } / Double(max(1, splits.count)) }
    func meanTiming() -> Double { splits.reduce(0) { $0 + $1.timing } / Double(max(1, splits.count)) }
    func fastestExit() -> Int { Int((splits.map(\.exitSpeed).max() ?? 0).rounded()) }
    func criticalGate() -> CamberRallySplit? { splits.max { $0.lost < $1.lost } }

    func comparisonKey() -> String {
        [lessonID, conditions.venue.id, conditions.surface.rawValue, conditions.sky.rawValue].joined(separator: "|")
    }

    func tier() -> Int {
        switch score() { case 90...: 3; case 78...: 2; case 60...: 1; default: 0 }
    }

    func medal() -> String {
        switch tier() { case 3: "Gold"; case 2: "Silver"; case 1: "Bronze"; default: "Practice" }
    }

    func coachSummary() -> String {
        guard let gate = criticalGate() else { return "Complete each gate to receive a score." }
        if score() >= 95 { return "Consistent inputs through the stage. Try a different surface to test the same technique." }
        if meanTiming() < meanPrecision() {
            return "Your setup was stronger than your timing. Revisit \(gate.title.lowercased()) and watch the amber band."
        }
        return "Review \(gate.title.lowercased()). Dial the suggested input range before starting the marker."
    }
}

struct CamberRallySession: Identifiable {
    let id = UUID()
    let lesson: CamberRallyLesson
    let conditions: CamberRallyConditions
    private(set) var splits: [CamberRallySplit] = []

    func currentGate() -> (any CamberRallyGate)? {
        lesson.gates.indices.contains(splits.count) ? lesson.gates[splits.count] : nil
    }

    func currentState() -> CamberRallyGateState {
        .init(conditions: conditions, position: splits.count, count: lesson.gates.count,
              entrySpeed: splits.last?.exitSpeed ?? 54 + 20 * conditions.car.acceleration(),
              tireHeat: splits.last?.heat ?? conditions.operatingHeat())
    }

    func remaining() -> Int { max(0, lesson.gates.count - splits.count) }
    func completion() -> Double { CamberRallyMath.fraction(splits.count, over: lesson.gates.count) }
    func progressTitle() -> String { "Gate \(min(splits.count + 1, lesson.gates.count)) of \(lesson.gates.count)" }

    mutating func commit(setting: Double, marker: Double, elapsed: Double) -> CamberRallySplit? {
        guard let gate = currentGate(), setting.isFinite, marker.isFinite, elapsed.isFinite else { return nil }
        let state = currentState()
        let move = CamberRallyMove(setting: CamberRallyMath.bound(setting), marker: CamberRallyMath.bound(marker), elapsed: max(0, elapsed))
        let waiting = reactionLoss(move, state: state)
        let loss = gate.lostSeconds(move, state: state) + waiting
        let velocity = CamberRallyMath.bound(gate.exitVelocity(move, state: state), 24, 162)
        let heat = CamberRallyMath.bound(0.82 * state.heat + 0.18 * conditions.operatingHeat() + gate.heatLoad(move, state: state))
        let score = max(0, gate.score(move, state) - Int((waiting * 4).rounded()))
        let split = CamberRallySplit(id: splits.count, gate: gate.id, title: gate.title, input: gate.input,
            setting: move.setting, target: gate.idealSetting(state), marker: move.marker, center: gate.idealMarker(state),
            band: gate.timingTolerance(state), precision: gate.settingQuality(move, state), timing: gate.timingQuality(move, state),
            score: score, seconds: sectorSeconds(state, exit: velocity) + loss, lost: loss,
            entrySpeed: state.entrySpeed, exitSpeed: velocity, heat: heat, note: gate.instruction(move, state: state))
        splits.append(split)
        return split
    }

    private func sectorSeconds(_ state: CamberRallyGateState, exit: Double) -> Double {
        let meters = (0.32 + 0.24 * conditions.venue.lengthFactor()) * min(6, max(1, conditions.venue.length)) * 1000 / Double(max(1, lesson.gates.count))
        return meters * 3.6 / max(30, (exit + state.entrySpeed) / 2)
    }

    private func reactionLoss(_ move: CamberRallyMove, state: CamberRallyGateState) -> Double {
        min(3, max(0, move.elapsed - state.timingPeriod() * 2) * 0.12)
    }

    func finish(at date: Date = Date()) -> CamberRallyResult? {
        guard !splits.isEmpty, remaining() == 0 else { return nil }
        return .init(id: id, lessonID: lesson.id, date: date, conditions: conditions, splits: splits)
    }
}

struct CamberRallyLog: Codable {
    private(set) var latest: [CamberRallyResult] = []
    private(set) var fastest: [String: Double] = [:]
    private(set) var highScores: [String: Int] = [:]
    private(set) var counts: [String: Int] = [:]
    private(set) var tiers: [String: Int] = [:]

    func bestScore(_ id: String) -> Int? { highScores[id] }
    func tier(_ id: String) -> Int { tiers[id, default: 0] }
    func totalRuns() -> Int { counts.values.reduce(0, +) }
    func medals() -> Int { tiers.values.filter { $0 > 0 }.count }
    func bestTime(for result: CamberRallyResult) -> Double? { fastest[result.comparisonKey()] }
    func runs(for lesson: String) -> Int { counts[lesson, default: 0] }

    mutating func record(_ result: CamberRallyResult) {
        guard let lesson = CamberRallySyllabus.lesson(named: result.lessonID), result.splits.count == lesson.gates.count,
              !latest.contains(where: { $0.id == result.id }) else { return }
        let id = result.lessonID
        counts[id, default: 0] += 1
        tiers[id] = max(tier(id), result.tier())
        highScores[id] = max(bestScore(id) ?? 0, result.score())
        fastest[result.comparisonKey()] = min(bestTime(for: result) ?? .infinity, result.elapsed())
        latest.insert(result, at: 0)
        latest = Array(latest.prefix(32))
    }

    static func load(from defaults: UserDefaults = .standard) -> Self {
        guard let data = defaults.data(forKey: "camber.rally.school.v1"),
              let log = try? JSONDecoder().decode(Self.self, from: data) else { return Self() }
        return log
    }

    func persist(to defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: "camber.rally.school.v1") }
    }
}

struct CamberRallyBaseline {
    let fastest: Double?
    let previous: CamberRallyResult?
    var earnedCredits = 0
    var earnedReputation = 0

    func elapsedDelta(for result: CamberRallyResult) -> Double? {
        previous.map { result.elapsed() - $0.elapsed() }
    }

    func splitDelta(for split: CamberRallySplit) -> Double? {
        guard let earlier = previous?.splits.first(where: { $0.id == split.id && $0.gate == split.gate }) else { return nil }
        return split.seconds - earlier.seconds
    }

    func greatestChange(in result: CamberRallyResult) -> CamberRallySplit? {
        result.splits.max { abs(splitDelta(for: $0) ?? 0) < abs(splitDelta(for: $1) ?? 0) }
    }
}

extension CamberRallyLog {
    func baseline(for result: CamberRallyResult) -> CamberRallyBaseline {
        let reference = latest.first { $0.id != result.id && $0.date <= result.date && $0.comparisonKey() == result.comparisonKey() }
        return .init(fastest: bestTime(for: result), previous: reference)
    }
}

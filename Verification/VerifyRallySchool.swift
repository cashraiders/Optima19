import Foundation

@main
struct CamberRallyVerification {
    static func main() throws {
        let suiteName = "camber.rally.verify." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        var gateIDs = Set<String>()
        var attempts = 0
        let lessons = CamberRallySyllabus.lessons
        precondition(Set(lessons.map(\.id)).count == lessons.count)
        for surface in CamberRallySurface.allCases {
            for sky in CamberRallySky.allCases {
                for lesson in lessons {
                    let environment = conditions(surface, sky)
                    let ideal = exercise(lesson, environment, perfect: true)
                    let late = exercise(lesson, environment, perfect: false)
                    gateIDs.formUnion(ideal.splits.map(\.gate))
                    precondition(ideal.score() == 100 && ideal.cleanGates() == lesson.gates.count)
                    precondition(ideal.tier() == 3 && ideal.lostTime() < 0.0001)
                    precondition(late.score() < 30 && late.lostTime() > 0)
                    precondition(ideal.comparisonKey() == late.comparisonKey())
                    precondition(ideal.elapsed() > 0 && late.elapsed() > 0)
                    attempts += 2
                }
            }
        }
        precondition(gateIDs.count == 24)
        verifyPersistence(defaults)
        print("Verified \(lessons.count) lessons, \(gateIDs.count) gates, \(attempts) stages across every surface/weather mix; precision, timing, heat, entry speed, records and replay comparisons passed.")
    }

    private static func conditions(_ surface: CamberRallySurface, _ sky: CamberRallySky) -> CamberRallyConditions {
        .init(surface: surface, sky: sky,
              venue: .init(id: "qa-loop", name: "Quarry Loop", length: 3.8, bends: 13, traction: 0.86),
              car: .init(name: "Bench car", chassis: "Kestrel RS", power: 185, grip: 56, handling: 59))
    }

    private static func exercise(_ lesson: CamberRallyLesson, _ env: CamberRallyConditions, perfect: Bool) -> CamberRallyResult {
        var session = CamberRallySession(lesson: lesson, conditions: env)
        precondition(session.finish() == nil && session.commit(setting: .nan, marker: 0.5, elapsed: 1) == nil)
        while let gate = session.currentGate() {
            let state = session.currentState()
            let target = gate.idealSetting(state)
            let marker = gate.idealMarker(state)
            precondition((0...1).contains(target) && (0...1).contains(marker))
            precondition(gate.recommendedRange(state).contains(CamberRallyMath.percentage(target)))
            precondition(gate.timingBand(state).contains(marker))
            let setting = perfect ? target : (target > 0.5 ? 0 : 1)
            let point = perfect ? marker : (marker > 0.5 ? 0 : 1)
            let time = perfect ? state.timingPeriod() * marker / 2 : 30
            if perfect { precondition(abs(state.marker(elapsed: time) - marker) < 0.00001) }
            let split = session.commit(setting: setting, marker: point, elapsed: time)!
            precondition((0...1).contains(split.heat) && (24...162).contains(split.exitSpeed))
            precondition(abs(session.currentState().entrySpeed - split.exitSpeed) < 0.00001)
            precondition((0...100).contains(split.score) && !split.note.isEmpty)
        }
        precondition(session.remaining() == 0 && session.completion() == 1)
        precondition(session.commit(setting: 0.5, marker: 0.5, elapsed: 1) == nil)
        return session.finish()!
    }

    private static func verifyPersistence(_ defaults: UserDefaults) {
        let lesson = CamberRallySyllabus.lessons[0]
        let setup = conditions(.tarmac, .clear)
        let first = exercise(lesson, setup, perfect: false)
        let next = exercise(lesson, setup, perfect: true)
        let wet = exercise(lesson, conditions(.gravel, .drizzle), perfect: true)
        var log = CamberRallyLog()
        log.record(first)
        let baseline = log.baseline(for: next)
        precondition(baseline.previous?.id == first.id && baseline.fastest == first.elapsed())
        precondition(baseline.elapsedDelta(for: next) != nil && baseline.greatestChange(in: next) != nil)
        log.record(next)
        log.record(next)
        precondition(log.runs(for: lesson.id) == 2 && log.bestScore(lesson.id) == 100 && log.tier(lesson.id) == 3)
        precondition(log.baseline(for: wet).previous == nil && log.bestTime(for: wet) == nil)
        log.record(wet)
        log.persist(to: defaults)
        let restored = CamberRallyLog.load(from: defaults)
        precondition(restored.latest == log.latest && restored.totalRuns() == 3 && restored.medals() == 1)
        precondition(restored.bestTime(for: next) == min(first.elapsed(), next.elapsed()))
    }
}

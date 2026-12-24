import Foundation

enum CamberRallyMath {
    static func bound(_ value: Double, _ low: Double = 0, _ high: Double = 1) -> Double {
        min(max(value.isFinite ? value : low, low), high)
    }

    static func percentage(_ value: Double) -> Int { Int((bound(value) * 100).rounded()) }

    static func fraction(_ value: Int, over maximum: Int) -> Double {
        bound(Double(value) / Double(max(1, maximum)))
    }

    static func approach(_ value: Double, target: Double, softness: Double) -> Double {
        exp(-pow(abs(value - target) / max(0.01, softness), 1.65))
    }

    static func margin(_ error: Double, deadband: Double) -> Double {
        max(0, abs(error) - deadband)
    }

    static func unitWave(_ elapsed: Double, period: Double) -> Double {
        let phase = max(0, elapsed).truncatingRemainder(dividingBy: max(0.4, period)) / max(0.4, period)
        return 1 - abs(2 * phase - 1)
    }

    static func seconds(_ value: Double) -> String { String(format: "%.2f s", value) }

    static func percentLabel(_ value: Double) -> String { "\(percentage(value))%" }
}

enum CamberRallySurface: String, CaseIterable, Identifiable, Codable {
    case tarmac = "Tarmac", gravel = "Gravel", clay = "Clay", snow = "Packed snow"
    var id: String { rawValue }

    func gripCoefficient() -> Double {
        switch self { case .tarmac: 0.96; case .gravel: 0.71; case .clay: 0.77; case .snow: 0.52 }
    }

    func corrugation() -> Double {
        switch self { case .tarmac: 0.13; case .gravel: 0.74; case .clay: 0.33; case .snow: 0.47 }
    }

    func drainage() -> Double {
        switch self { case .tarmac: 0.44; case .gravel: 0.79; case .clay: 0.25; case .snow: 0.12 }
    }

    func heatRetention() -> Double {
        switch self { case .tarmac: 0.92; case .gravel: 0.64; case .clay: 0.73; case .snow: 0.31 }
    }

    func lineDetail() -> String {
        switch self {
        case .tarmac: "Painted edges and a firm racing line."
        case .gravel: "A swept groove runs between loose shoulders."
        case .clay: "Shallow ruts gather water on the inside."
        case .snow: "Compacted tracks offer the strongest purchase."
        }
    }

    func symbol() -> String {
        switch self { case .tarmac: "road.lanes"; case .gravel: "circle.grid.3x3.fill"; case .clay: "water.waves"; case .snow: "snowflake" }
    }
}

enum CamberRallySky: String, CaseIterable, Identifiable, Codable {
    case clear = "Clear", drizzle = "Drizzle", fog = "Fog", frost = "Morning frost"
    var id: String { rawValue }

    func moisture() -> Double {
        switch self { case .clear: 0.02; case .drizzle: 0.81; case .fog: 0.39; case .frost: 0.51 }
    }

    func visibility() -> Double {
        switch self { case .clear: 1; case .drizzle: 0.76; case .fog: 0.46; case .frost: 0.88 }
    }

    func temperature() -> Double {
        switch self { case .clear: 0.78; case .drizzle: 0.46; case .fog: 0.35; case .frost: 0.11 }
    }

    func symbol() -> String {
        switch self { case .clear: "sun.max"; case .drizzle: "cloud.drizzle"; case .fog: "cloud.fog"; case .frost: "thermometer.snowflake" }
    }
}

struct CamberRallyMachine: Codable, Equatable {
    let name: String
    let chassis: String
    let power: Int
    let grip: Int
    let handling: Int

    func acceleration() -> Double { CamberRallyMath.bound(Double(power) / 420, 0.18, 1) }
    func contact() -> Double { CamberRallyMath.bound(Double(grip) / 125, 0.15, 1) }
    func balance() -> Double { CamberRallyMath.bound(Double(handling) / 130, 0.15, 1) }
}

struct CamberRallyVenue: Codable, Equatable {
    let id: String
    let name: String
    let length: Double
    let bends: Int
    let traction: Double

    func complexity() -> Double { CamberRallyMath.bound(Double(bends) / max(1, length) / 7) }
    func lengthFactor() -> Double { CamberRallyMath.bound(length / 6) }
    func purchase() -> Double { CamberRallyMath.bound(traction, 0.2, 1) }
}

struct CamberRallyConditions: Codable, Equatable {
    let surface: CamberRallySurface
    let sky: CamberRallySky
    let venue: CamberRallyVenue
    let car: CamberRallyMachine

    func standingWater() -> Double { sky.moisture() * (1 - 0.65 * surface.drainage()) }
    func availableGrip() -> Double {
        CamberRallyMath.bound(surface.gripCoefficient() * (1 - 0.34 * standingWater()) * (0.76 + 0.24 * venue.purchase()) + 0.12 * car.contact())
    }
    func wheelTravel() -> Double { surface.corrugation() * (1 - 0.23 * car.balance()) }
    func operatingHeat() -> Double { surface.heatRetention() * (0.32 + 0.68 * sky.temperature()) }
    func sightDistance() -> Double { sky.visibility() * (1 - 0.22 * venue.complexity()) }
    func stoppingLoad() -> Double {
        CamberRallyMath.bound(0.43 + 0.35 * car.acceleration() + 0.21 * (1 - availableGrip()))
    }
}

struct CamberRallyGateState {
    let conditions: CamberRallyConditions
    let position: Int
    let count: Int
    let entrySpeed: Double
    let tireHeat: Double

    var slip: Double { 1 - conditions.availableGrip() }
    var blind: Double { 1 - conditions.sightDistance() }
    var bumps: Double { conditions.wheelTravel() }
    var water: Double { conditions.standingWater() }
    var speed: Double { CamberRallyMath.bound((entrySpeed - 35) / 110) }
    var heat: Double { tireHeat }
    var bend: Double { conditions.venue.complexity() }
    var power: Double { conditions.car.acceleration() }
    var flex: Double { 1 - conditions.car.balance() }
    var stage: Double { Double(position) / Double(max(1, count - 1)) }

    func timingPeriod() -> Double {
        3.8 - 0.56 * speed + 0.43 * blind + 0.34 * bumps
    }

    func marker(elapsed: Double) -> Double {
        CamberRallyMath.unitWave(elapsed, period: timingPeriod())
    }
}

enum CamberRallyInput: String, Codable {
    case brake = "Brake pressure", power = "Throttle opening", steer = "Steering input"
    case line = "Road position", release = "Brake release", damping = "Damper travel"
    case gear = "Shift point", coast = "Coasting distance"

    func scaleLabels() -> (String, String) {
        switch self {
        case .brake: ("Light", "Firm")
        case .power: ("Feather", "Full")
        case .steer: ("Shallow", "Deep")
        case .line: ("Inside", "Outside")
        case .release: ("Hold", "Release")
        case .damping: ("Short", "Long")
        case .gear: ("Low revs", "High revs")
        case .coast: ("Short", "Long")
        }
    }

    func symbol() -> String {
        switch self {
        case .brake, .release: "circle.dashed.inset.filled"
        case .power, .gear: "gauge.with.dots.needle.67percent"
        case .steer, .line: "steeringwheel"
        case .damping, .coast: "arrow.left.and.right"
        }
    }
}

struct CamberRallyMove {
    let setting: Double
    let marker: Double
    let elapsed: Double
}

protocol CamberRallyGate {
    var id: String { get }
    var title: String { get }
    var cue: String { get }
    var input: CamberRallyInput { get }
    func idealSetting(_ state: CamberRallyGateState) -> Double
    func idealMarker(_ state: CamberRallyGateState) -> Double
    func settingTolerance(_ state: CamberRallyGateState) -> Double
    func timingTolerance(_ state: CamberRallyGateState) -> Double
    func lostSeconds(_ move: CamberRallyMove, state: CamberRallyGateState) -> Double
    func exitVelocity(_ move: CamberRallyMove, state: CamberRallyGateState) -> Double
    func heatLoad(_ move: CamberRallyMove, state: CamberRallyGateState) -> Double
    func instruction(_ move: CamberRallyMove, state: CamberRallyGateState) -> String
}

extension CamberRallyGate {
    func setupError(_ move: CamberRallyMove, _ state: CamberRallyGateState) -> Double {
        move.setting - idealSetting(state)
    }
    func timingError(_ move: CamberRallyMove, _ state: CamberRallyGateState) -> Double {
        move.marker - idealMarker(state)
    }
    func settingQuality(_ move: CamberRallyMove, _ state: CamberRallyGateState) -> Double {
        CamberRallyMath.approach(move.setting, target: idealSetting(state), softness: settingTolerance(state) * 2.4)
    }
    func timingQuality(_ move: CamberRallyMove, _ state: CamberRallyGateState) -> Double {
        CamberRallyMath.approach(move.marker, target: idealMarker(state), softness: timingTolerance(state) * 2.8)
    }
    func timingBand(_ state: CamberRallyGateState) -> ClosedRange<Double> {
        (idealMarker(state) - timingTolerance(state))...(idealMarker(state) + timingTolerance(state))
    }
    func recommendedRange(_ state: CamberRallyGateState) -> ClosedRange<Int> {
        let target = idealSetting(state), spread = settingTolerance(state)
        return CamberRallyMath.percentage(target - spread)...CamberRallyMath.percentage(target + spread)
    }
    func score(_ move: CamberRallyMove, _ state: CamberRallyGateState) -> Int {
        let score = 0.50 * settingQuality(move, state) + 0.40 * timingQuality(move, state)
            + 0.10 * (1 - CamberRallyMath.bound(lostSeconds(move, state: state) / 3.5))
        return CamberRallyMath.percentage(score)
    }
}

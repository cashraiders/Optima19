import Foundation

struct CamberRallySplitGate: CamberRallyGate {
    let id = "split"
    let title = "Split-grip stop"
    let cue = "Load both sides progressively where the surface changes halfway across the lane."
    let input = CamberRallyInput.brake

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.61 - 0.23 * s.slip - 0.12 * s.water + 0.08 * s.heat
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.43 - 0.11 * s.bumps - 0.08 * s.speed
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.085 - 0.035 * s.water
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.083 - 0.03 * s.slip
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (3.6 + s.water) + under * (2.0 + s.speed) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.64
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        53 + 13 * s.speed - 16 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.15 * move.setting
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The low-grip side locked first. Reduce the initial pressure."
            : "The stopping distance stretched. Raise the pressure gently."
    }
}

struct CamberRallyBridgeGate: CamberRallyGate {
    let id = "gate"
    let title = "Narrow bridge"
    let cue = "Center the car between the bridge posts before the deck begins."
    let input = CamberRallyInput.line

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.50 - 0.075 * s.bumps + 0.05 * s.bend
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.39 - 0.13 * s.blind + 0.05 * s.speed
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.070 + 0.015 * (1 - s.bumps)
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.080 - 0.02 * s.blind
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (3.4 + s.speed) + under * (3.1 + s.flex) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.64
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        70 + 15 * s.power - 10 * s.blind - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        -0.045 + 0.03 * s.speed
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The outside post narrowed the exit. Move toward the center."
            : "The inside post cut into your line. Give it more clearance."
    }
}

struct CamberRallyDescentGate: CamberRallyGate {
    let id = "descent"
    let title = "Descent control"
    let cue = "Check the speed early on the long downhill braking lane."
    let input = CamberRallyInput.brake

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.60 + 0.20 * s.speed - 0.19 * s.slip + 0.07 * s.stage
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.39 - 0.11 * s.speed - 0.07 * s.blind
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.10 - 0.04 * s.heat
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.083 - 0.027 * s.speed
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.8 + s.heat) + under * (3.1 + s.speed) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.64
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        68 + 16 * s.speed - 17 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.16 * move.setting + 0.025
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "Excessive braking loaded the fronts downhill. Reduce pressure."
            : "Speed continued building down the grade. Brake more firmly."
    }
}

struct CamberRallyApexGate: CamberRallyGate {
    let id = "apex"
    let title = "Late apex"
    let cue = "Hold the approach until the late apex comes into view."
    let input = CamberRallyInput.release

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.44 + 0.16 * s.bend - 0.13 * s.blind
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.66 + 0.10 * s.blind - 0.08 * s.speed
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.095 - 0.03 * s.bend
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.07 + 0.018 * (1 - s.blind)
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (3.2 + s.bend) + under * (2.1 + s.flex) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.64
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        59 + 23 * move.setting + 8 * s.power - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.11 * (1 - move.setting)
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "Early release drew the car toward the first marker. Hold the load."
            : "The late apex slipped behind you. Let the brakes off more."
    }
}

struct CamberRallyCutGate: CamberRallyGate {
    let id = "cut"
    let title = "Rock shelf"
    let cue = "Keep the inside tires clear of the exposed rock at the apex."
    let input = CamberRallyInput.line

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.65 + 0.18 * s.bumps + 0.06 * s.blind
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.48 - 0.11 * s.blind - 0.08 * s.speed
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.10 - 0.045 * s.bumps
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.083 - 0.03 * s.blind
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (1.9 + s.water) + under * (3.7 + s.bumps) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.64
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        63 + 13 * s.speed - 4 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.04 + 0.06 * s.bumps
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The extra width lengthened the route. Move slightly inward."
            : "The inner tire brushed the rock shelf. Choose a wider line."
    }
}

struct CamberRallyFinishGate: CamberRallyGate {
    let id = "finish"
    let title = "Flying finish"
    let cue = "Straighten through the timing beams and carry speed over the line."
    let input = CamberRallyInput.power

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.86 - 0.19 * s.slip - 0.11 * s.bumps + 0.05 * s.heat
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.68 - 0.13 * s.blind + 0.07 * s.speed
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.12 - 0.035 * s.power
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.09 - 0.035 * s.speed
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.9 + s.slip) + under * (2.7 + s.power) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.64
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        82 + 37 * move.setting + 13 * s.power - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.15 * move.setting - 0.015
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The final burst spun the wheels at the beam. Trim the last opening."
            : "There was traction left at the line. Carry a stronger finish."
    }
}


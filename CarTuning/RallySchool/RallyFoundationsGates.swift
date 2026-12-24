import Foundation

struct CamberRallyThresholdGate: CamberRallyGate {
    let id = "threshold"
    let title = "Threshold braking"
    let cue = "Build pressure before the marshal line. A hot tire needs a gentler squeeze."
    let input = CamberRallyInput.brake

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.68 - 0.26 * s.slip + 0.14 * s.speed - 0.08 * s.heat
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.49 - 0.19 * s.blind - 0.07 * s.speed
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.085 + 0.04 * (1 - s.bumps)
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.075 + 0.04 * (1 - s.speed)
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.9 + s.slip) + under * (1.7 + s.speed) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.10
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        70 + 14 * s.speed - 19 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.12 * move.setting + 0.04 * s.speed
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "Too much brake used up the front contact patch."
            : "A firmer initial squeeze would bring the nose to the marker."
    }
}

struct CamberRallyTrailGate: CamberRallyGate {
    let id = "trail"
    let title = "Trail release"
    let cue = "Release the brake as the car rotates into the painted pocket."
    let input = CamberRallyInput.release

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.58 + 0.18 * s.bend - 0.16 * s.slip
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.60 - 0.14 * s.flex + 0.06 * s.speed
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.075 + 0.04 * (1 - s.flex)
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.065 + 0.045 * (1 - s.slip)
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.2 + s.flex) + under * (2.6 + s.bend) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.10
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        54 + 21 * move.setting + 8 * s.power - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.11 * (1 - move.setting)
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The front unloaded before turn-in. Hold pressure a little longer."
            : "The front stayed loaded into the apex. Release more brake."
    }
}

struct CamberRallyCrestGate: CamberRallyGate {
    let id = "crest"
    let title = "Blind crest"
    let cue = "Choose a lift distance on the approach and commit before the skyline disappears."
    let input = CamberRallyInput.coast

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.42 + 0.25 * s.blind + 0.12 * s.speed
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.41 - 0.17 * s.blind + 0.07 * (1 - s.bumps)
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.10 - 0.035 * s.blind
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.08 - 0.025 * s.speed
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * 1.8 + under * (3.4 + s.blind) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.10
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        90 + 15 * s.power - 28 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        -0.09 * move.setting
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The car settled well before the crest. Shorten the lift."
            : "The chassis stayed light beyond the brow. Begin coasting sooner."
    }
}

struct CamberRallyHairpinGate: CamberRallyGate {
    let id = "hairpin"
    let title = "Pin-turn rotation"
    let cue = "Rotate toward the inner cone after the straight braking zone."
    let input = CamberRallyInput.steer

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.71 - 0.21 * s.slip + 0.12 * s.flex
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.66 - 0.15 * s.bend + 0.08 * s.blind
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.085 + 0.025 * (1 - s.speed)
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.065 + 0.03 * (1 - s.bumps)
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (3.1 + s.speed) + under * (2.3 + s.flex) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.10
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        44 + 17 * s.power - 9 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.14 * move.setting * (0.6 + s.speed)
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The steering scrubbed speed at full lock. Open the radius."
            : "The car ran outside the inner cone. Add rotation."
    }
}

struct CamberRallyLaunchGate: CamberRallyGate {
    let id = "launch"
    let title = "Gravel launch"
    let cue = "Roll into the throttle as the driven wheels reach the swept strip."
    let input = CamberRallyInput.power

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.73 - 0.32 * s.slip - 0.19 * s.power + 0.08 * s.heat
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.36 + 0.21 * s.bumps + 0.09 * s.water
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.11 - 0.045 * s.power
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.095 - 0.03 * s.slip
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (3.6 + s.power) + under * 1.9 + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.10
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        46 + 45 * move.setting * (0.8 + 0.2 * s.power) - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.13 * move.setting * (0.5 + s.slip)
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "Wheelspin carried the revs past the available grip. Feed in less throttle."
            : "The launch bogged down. Add throttle at the release mark."
    }
}

struct CamberRallyCamberGate: CamberRallyGate {
    let id = "camber"
    let title = "Off-camber traverse"
    let cue = "Carry the car toward the banked half before the surface falls away."
    let input = CamberRallyInput.line

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.41 - 0.17 * s.slip - 0.08 * s.bumps + 0.06 * s.bend
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.47 - 0.15 * s.water + 0.06 * s.flex
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.105 - 0.05 * s.slip
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.09 - 0.03 * s.flex
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (3.5 + s.water) + under * 1.5 + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.10
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        66 + 11 * s.speed - 12 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.035 + 0.065 * move.setting
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The outside edge pulled the car downhill. Stay closer to the banking."
            : "The approach pinched the bend. Allow more room."
    }
}


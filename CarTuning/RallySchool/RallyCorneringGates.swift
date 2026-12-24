import Foundation

struct CamberRallyChicaneGate: CamberRallyGate {
    let id = "chicane"
    let title = "Offset chicane"
    let cue = "Change direction in the gap between the staggered marker pairs."
    let input = CamberRallyInput.steer

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.51 + 0.19 * s.bend - 0.13 * s.speed + 0.09 * s.flex
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.53 - 0.12 * s.bumps + 0.06 * s.stage
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.095 - 0.032 * s.bend
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.08 - 0.027 * s.speed
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.5 + s.flex) + under * (2.5 + s.bend) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.28
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        62 + 20 * s.speed - 12 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.075 + 0.05 * move.setting
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The second change of direction had too much lock. Use a smaller input."
            : "The car missed the offset. Give the first flick more angle."
    }
}

struct CamberRallyDeepWaterGate: CamberRallyGate {
    let id = "deepwater"
    let title = "Wet crossing"
    let cue = "Set a steady pedal fraction for the standing water between the blue boards."
    let input = CamberRallyInput.power

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.58 - 0.23 * s.water - 0.14 * s.slip + 0.05 * s.heat
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.42 + 0.19 * s.water + 0.04 * s.flex
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.10 - 0.045 * s.water
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.10 - 0.03 * s.blind
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (3.2 + 1.4 * s.water) + under * 1.4 + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.28
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        55 + 23 * move.setting - 9 * s.water - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        -0.10 * s.water + 0.03 * move.setting
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The tires skimmed the water. Use a steadier, smaller opening."
            : "The engine lost momentum in the crossing. Hold more throttle."
    }
}

struct CamberRallyRutsGate: CamberRallyGate {
    let id = "ruts"
    let title = "Rutted channel"
    let cue = "Place the tires in the groove before it curves toward the berm."
    let input = CamberRallyInput.line

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.49 - 0.16 * s.bumps + 0.12 * s.water
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.46 - 0.11 * s.blind + 0.08 * s.stage
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.105 - 0.055 * s.bumps
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.084 - 0.026 * s.water
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.8 + s.bumps) + under * (2.4 + s.water) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.28
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        59 + 13 * s.speed - 7 * s.bumps - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.045 + 0.045 * s.bumps
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The outside wheel climbed the rut wall. Move inward."
            : "The inside wheel caught the lip. Move toward the center of the groove."
    }
}

struct CamberRallyCompressionGate: CamberRallyGate {
    let id = "compression"
    let title = "Compression pocket"
    let cue = "Reserve suspension travel for the dip marked by the low yellow gate."
    let input = CamberRallyInput.damping

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.53 + 0.25 * s.bumps + 0.13 * s.speed
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.54 - 0.13 * s.speed - 0.06 * s.blind
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.105 - 0.035 * s.speed
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.07 + 0.03 * (1 - s.bumps)
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * 1.6 + under * (3.5 + s.speed) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.28
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        76 + 16 * s.speed - 8 * s.bumps - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.07 * (1 - move.setting) + 0.03 * s.speed
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The rebound lingered past the dip. Reduce reserved travel."
            : "The suspension reached its stop. Leave more travel for the compression."
    }
}

struct CamberRallyExitGate: CamberRallyGate {
    let id = "exit"
    let title = "Exit drive"
    let cue = "Unwind the wheel and feed the engine onto the exit straight."
    let input = CamberRallyInput.power

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.79 - 0.24 * s.slip - 0.16 * s.power + 0.06 * s.heat
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.65 + 0.10 * s.slip - 0.08 * s.bend
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.10 - 0.035 * s.power
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.095 - 0.035 * s.slip
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (3.4 + s.slip) + under * (2.1 + s.power) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.28
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        68 + 42 * move.setting + 8 * s.power - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.14 * move.setting
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "Power arrived while the tires were still cornering. Trim the opening."
            : "Unused straight-line grip cost exit speed. Add throttle."
    }
}

struct CamberRallySwitchbackGate: CamberRallyGate {
    let id = "switchback"
    let title = "Switchback link"
    let cue = "Leave a wider approach for the second half of the switchback."
    let input = CamberRallyInput.line

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.65 + 0.13 * s.bend - 0.11 * s.water
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.55 - 0.14 * s.flex + 0.07 * s.slip
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.11 - 0.045 * s.bend
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.087 - 0.03 * s.flex
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.4 + s.water) + under * (2.8 + s.bend) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.28
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        57 + 17 * move.setting - 6 * s.flex - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.065 + 0.05 * (1 - move.setting)
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The outside shoulder left too little room for turn two. Narrow the setup."
            : "The second turn tightened sharply. Use more entry width."
    }
}


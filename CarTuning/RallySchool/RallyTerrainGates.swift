import Foundation

struct CamberRallyUpshiftGate: CamberRallyGate {
    let id = "upshift"
    let title = "Short-shift climb"
    let cue = "Choose the rev point that keeps traction on the rising lane."
    let input = CamberRallyInput.gear

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.68 - 0.24 * s.slip - 0.10 * s.power + 0.10 * s.speed
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.58 - 0.13 * s.slip + 0.07 * s.heat
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.10 - 0.03 * s.slip
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.078 + 0.025 * (1 - s.power)
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.7 + s.slip) + under * (2.9 - s.power) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.46
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        64 + 28 * move.setting + 9 * s.power - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.09 * move.setting - 0.025
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The high-rev shift broke traction. Select the next ratio sooner."
            : "The next gear pulled below its useful range. Hold the ratio longer."
    }
}

struct CamberRallyDownshiftGate: CamberRallyGate {
    let id = "downshift"
    let title = "Downshift match"
    let cue = "Match road speed before selecting the shorter ratio."
    let input = CamberRallyInput.gear

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.44 + 0.23 * s.speed - 0.10 * s.slip
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.48 - 0.12 * s.flex + 0.10 * s.water
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.10 - 0.035 * s.speed
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.083 - 0.035 * s.slip
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.9 + s.speed) + under * (2.6 + s.slip) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.46
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        50 + 21 * s.speed + 9 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.07 + 0.06 * move.setting
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The downshift pushed the driven wheels. Reduce your rev match."
            : "The downshift dragged the axle. Raise the engine speed."
    }
}

struct CamberRallySweepGate: CamberRallyGate {
    let id = "sweep"
    let title = "Long sweeper"
    let cue = "Settle into one continuous arc through the long outside gate."
    let input = CamberRallyInput.steer

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.40 + 0.15 * s.bend - 0.13 * s.speed + 0.10 * s.flex
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.52 + 0.07 * s.speed - 0.11 * s.blind
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.09 - 0.03 * s.speed
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.09 + 0.025 * (1 - s.bend)
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (3 + s.speed) + under * (2.1 + s.bend) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.46
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        81 + 17 * s.speed - 18 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.12 * move.setting * (1 + s.speed)
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The front washed wide under sustained lock. Open your hands."
            : "The line never reached the inner gate. Tighten the arc."
    }
}

struct CamberRallyBermGate: CamberRallyGate {
    let id = "berm"
    let title = "Banked berm"
    let cue = "Pick the supported middle shelf before the banking builds."
    let input = CamberRallyInput.line

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.58 + 0.13 * s.speed - 0.11 * s.bumps
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.47 + 0.12 * s.bend - 0.07 * s.blind
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.115 - 0.04 * s.bumps
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.085 + 0.018 * s.slip
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (3.0 + s.bumps) + under * 2.4 + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.46
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        73 + 17 * move.setting + 7 * s.speed - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.085 + 0.03 * s.speed
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The car reached the loose crown. Drop to the supporting shelf."
            : "The flat inside offered little banking. Move outward."
    }
}

struct CamberRallyWashGate: CamberRallyGate {
    let id = "wash"
    let title = "Washboards"
    let cue = "Let the wheels track the ripples instead of bouncing across their peaks."
    let input = CamberRallyInput.damping

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.41 + 0.32 * s.bumps + 0.11 * s.flex
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.43 + 0.17 * s.bumps - 0.07 * s.speed
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.11 - 0.047 * s.bumps
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.096 - 0.033 * s.speed
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.4 + s.speed) + under * (3.2 + s.bumps) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.46
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        70 + 12 * s.power - 15 * s.bumps - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        0.05 + 0.08 * s.bumps * (1 - move.setting)
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The body oscillated after the ripples. Shorten the travel setting."
            : "The axle skipped across the crowns. Allow more travel."
    }
}

struct CamberRallyHeatGate: CamberRallyGate {
    let id = "heat"
    let title = "Tire management"
    let cue = "Use the cooling lane to bring the tires back into their working window."
    let input = CamberRallyInput.coast

    func idealSetting(_ s: CamberRallyGateState) -> Double {
        0.30 + 0.41 * s.heat + 0.12 * s.speed
    }

    func idealMarker(_ s: CamberRallyGateState) -> Double {
        0.47 - 0.13 * s.heat + 0.08 * s.stage
    }

    func settingTolerance(_ s: CamberRallyGateState) -> Double {
        0.125 - 0.04 * s.heat
    }

    func timingTolerance(_ s: CamberRallyGateState) -> Double {
        0.095 + 0.025 * s.water
    }

    func lostSeconds(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        let error = setupError(move, s)
        let over = max(0, error), under = max(0, -error)
        return over * (2.2 + s.stage) + under * (1.8 + 2 * s.heat) + CamberRallyMath.margin(timingError(move, s), deadband: timingTolerance(s)) * 2.46
    }

    func exitVelocity(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        76 + 14 * s.speed - 29 * move.setting - 4 * lostSeconds(move, state: s)
    }

    func heatLoad(_ move: CamberRallyMove, state s: CamberRallyGateState) -> Double {
        -0.19 * move.setting
    }

    func instruction(_ move: CamberRallyMove, state s: CamberRallyGateState) -> String {
        let error = setupError(move, s)
        if abs(error) <= settingTolerance(s) { return timingAdvice(move, s) }
        return error > 0 ? "The long lift gave away distance. Return to power earlier."
            : "The tire stayed hot. Use more of the cooling lane."
    }
}


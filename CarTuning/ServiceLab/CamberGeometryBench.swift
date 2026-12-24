import Foundation

nonisolated enum CamberGeometryBench {
  static let station = CamberServiceStation(
    id: .geometry, name: "Alignment rack", symbol: "scope",
    brief: "Use alignment targets and loaded roller tests to explain steering and tire symptoms.",
    faults: [
      traceFrontToe(), traceCamberSplit(), traceCasterTrail(), traceThrustAngle(), traceRunout(),
    ],
    probes: [
      procedureToeSweep(), procedureCamberCross(), procedureCasterCross(), procedureRearThrust(),
      procedureRimRunout(), procedureLateralDrift(), procedureSteerOscillation(),
    ])

  private static func traceFrontToe() -> CamberServiceFault {
    CamberServiceFault(
      id: "frontToe", name: "Excess front toe-out",
      complaint: "The car wanders through the straight and scrubs its front tires.",
      repair: "Set front toe on the rack", minutes: 18, primary: "toeSweep",
      corroboration: "steerOscillation",
      introduce: induceFrontToe, rectify: restoreFrontToe, evidence: substantiateFrontToe)
  }

  private static func induceFrontToe(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.frontToe, to: 0.06 - 0.52 * severity)
  }

  private static func restoreFrontToe(_ rig: inout CamberServiceRig) {
    rig.set(.frontToe, to: 0.06)
  }

  private static func substantiateFrontToe(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("toeSweep", direction: .below, weight: 2)
      + evidence.points("steerOscillation", direction: .above, weight: 1)
  }

  private static func traceCamberSplit() -> CamberServiceFault {
    CamberServiceFault(
      id: "camberSplit", name: "Unequal front camber",
      complaint: "The car drifts toward one side on a level straight.",
      repair: "Balance the front camber", minutes: 22, primary: "camberCross",
      corroboration: "lateralDrift",
      introduce: induceCamberSplit, rectify: restoreCamberSplit, evidence: substantiateCamberSplit)
  }

  private static func induceCamberSplit(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.camberSplit, to: 0.12 + 1.34 * severity)
  }

  private static func restoreCamberSplit(_ rig: inout CamberServiceRig) {
    rig.set(.camberSplit, to: 0.12)
  }

  private static func substantiateCamberSplit(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("camberCross", direction: .above, weight: 2)
      + evidence.points("lateralDrift", direction: .above, weight: 1)
  }

  private static func traceCasterTrail() -> CamberServiceFault {
    CamberServiceFault(
      id: "casterTrail", name: "Unequal caster trail",
      complaint: "The steering unwinds more slowly after one direction of corner.",
      repair: "Match the caster adjustment", minutes: 24, primary: "casterCross",
      corroboration: "lateralDrift",
      introduce: induceCasterTrail, rectify: restoreCasterTrail, evidence: substantiateCasterTrail)
  }

  private static func induceCasterTrail(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.casterTrail, to: 0.18 + 1.57 * severity)
  }

  private static func restoreCasterTrail(_ rig: inout CamberServiceRig) {
    rig.set(.casterTrail, to: 0.18)
  }

  private static func substantiateCasterTrail(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("casterCross", direction: .above, weight: 2)
      + evidence.points("lateralDrift", direction: .above, weight: 1)
  }

  private static func traceThrustAngle() -> CamberServiceFault {
    CamberServiceFault(
      id: "thrustAngle", name: "Rear thrust misalignment",
      complaint: "The car travels straight with the wheel held slightly off center.",
      repair: "Square the rear thrust line", minutes: 29, primary: "lateralDrift",
      corroboration: "rearThrust",
      introduce: induceThrustAngle, rectify: restoreThrustAngle, evidence: substantiateThrustAngle)
  }

  private static func induceThrustAngle(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.thrustAngle, to: 0.02 + 0.46 * severity)
  }

  private static func restoreThrustAngle(_ rig: inout CamberServiceRig) {
    rig.set(.thrustAngle, to: 0.02)
  }

  private static func substantiateThrustAngle(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("lateralDrift", direction: .above, weight: 2)
      + evidence.points("rearThrust", direction: .above, weight: 1)
  }

  private static func traceRunout() -> CamberServiceFault {
    CamberServiceFault(
      id: "runout", name: "Bent wheel rim",
      complaint: "The wheel shakes through a narrow speed band and settles again.",
      repair: "Replace the distorted rim", minutes: 31, primary: "steerOscillation",
      corroboration: "rimRunout",
      introduce: induceRunout, rectify: restoreRunout, evidence: substantiateRunout)
  }

  private static func induceRunout(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.runout, to: 0.34 + 1.81 * severity)
  }

  private static func restoreRunout(_ rig: inout CamberServiceRig) {
    rig.set(.runout, to: 0.34)
  }

  private static func substantiateRunout(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("steerOscillation", direction: .above, weight: 2)
      + evidence.points("rimRunout", direction: .above, weight: 1)
  }

  private static func procedureToeSweep() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "toeSweep", name: "Front total toe",
      operation: "Set the steering reference and read both front alignment heads.", unit: "°",
      limits: -0.04...0.16, decimals: 2, minutes: 4, read: measureToeSweep)
  }

  private static func measureToeSweep(_ rig: CamberServiceRig) -> Double {
    let reference = 0.06 + rig.thermalLoad * 0.016
    return reference
      - 0.52 * rig.departure(.frontToe)
  }

  private static func procedureCamberCross() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "camberCross", name: "Camber difference",
      operation: "Compare the inclination at normal loaded ride height.", unit: "°",
      limits: 0.0...0.3, decimals: 2, minutes: 3, read: measureCamberCross)
  }

  private static func measureCamberCross(_ rig: CamberServiceRig) -> Double {
    let reference = 0.15 + rig.referenceBias * 0.024
    return reference
      + 1.36 * rig.departure(.camberSplit)
  }

  private static func procedureCasterCross() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "casterCross", name: "Caster difference",
      operation: "Sweep left and right on the turn plates and compare caster.", unit: "°",
      limits: 0.0...0.4, decimals: 2, minutes: 5, read: measureCasterCross)
  }

  private static func measureCasterCross(_ rig: CamberServiceRig) -> Double {
    let reference = 0.2 + rig.axleLoad * 0.032
    return reference
      + 1.58 * rig.departure(.casterTrail)
  }

  private static func procedureRearThrust() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "rearThrust", name: "Thrust direction",
      operation: "Measure the rear-wheel centerline against the chassis target.", unit: "°",
      limits: -0.08...0.12, decimals: 2, minutes: 4, read: measureRearThrust)
  }

  private static func measureRearThrust(_ rig: CamberServiceRig) -> Double {
    let reference = 0.02 + rig.thermalLoad * 0.016
    return reference
      + 0.47 * rig.departure(.thrustAngle)
  }

  private static func procedureRimRunout() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "rimRunout", name: "Radial runout",
      operation: "Rotate the reference wheel through one full dial-gauge sweep.", unit: "mm",
      limits: 0.1...0.6, decimals: 2, minutes: 3, read: measureRimRunout)
  }

  private static func measureRimRunout(_ rig: CamberServiceRig) -> Double {
    let reference = 0.35 + rig.referenceBias * 0.04
    return reference
      + 1.84 * rig.departure(.runout)
  }

  private static func procedureLateralDrift() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "lateralDrift", name: "Straight-line drift",
      operation: "Measure lateral drift over the marked roller interval.", unit: "cm",
      limits: 0.0...5.0, decimals: 1, minutes: 6, read: measureLateralDrift)
  }

  private static func measureLateralDrift(_ rig: CamberServiceRig) -> Double {
    let reference = 2.5 + rig.axleLoad * 0.4
    return reference
      + 4.0 * rig.departure(.frontToe)
      + 14.0 * rig.departure(.camberSplit)
      + 10.0 * rig.departure(.casterTrail)
      + 12.0 * rig.departure(.thrustAngle)
  }

  private static func procedureSteerOscillation() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "steerOscillation", name: "Steering oscillation",
      operation: "Log the peak steering-axis movement at the resonant speed.", unit: "°",
      limits: 0.05...0.35, decimals: 2, minutes: 5, read: measureSteerOscillation)
  }

  private static func measureSteerOscillation(_ rig: CamberServiceRig) -> Double {
    let reference = 0.2 + rig.thermalLoad * 0.024
    return reference
      + 0.4 * rig.departure(.frontToe)
      + 0.22 * rig.departure(.casterTrail)
      + 1.7 * rig.departure(.runout)
  }

}

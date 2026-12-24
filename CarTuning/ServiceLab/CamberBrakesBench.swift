import Foundation

nonisolated enum CamberBrakesBench {
  static let station = CamberServiceStation(
    id: .brakes, name: "Brake rollers", symbol: "circle.dashed",
    brief: "Read braking balance, disc variation and residual drag on a simulated roller stand.",
    faults: [
      traceDiscThickness(), traceSliderTravel(), traceFluidCompliance(), tracePadFriction(),
      traceBrakeReturn(),
    ],
    probes: [
      procedureDiscVariation(), procedureSliderStroke(), procedureFluidYield(),
      procedurePadCoefficient(), procedureReleaseLag(), procedureBrakeSpread(),
      procedureTorqueRipple(),
    ])

  private static func traceDiscThickness() -> CamberServiceFault {
    CamberServiceFault(
      id: "discThickness", name: "Uneven disc thickness",
      complaint: "The pedal pulses at a rate proportional to wheel speed.",
      repair: "Fit a matched disc pair", minutes: 37, primary: "torqueRipple",
      corroboration: "discVariation",
      introduce: induceDiscThickness, rectify: restoreDiscThickness,
      evidence: substantiateDiscThickness)
  }

  private static func induceDiscThickness(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.discThickness, to: 0.008 + 0.037 * severity)
  }

  private static func restoreDiscThickness(_ rig: inout CamberServiceRig) {
    rig.set(.discThickness, to: 0.008)
  }

  private static func substantiateDiscThickness(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("torqueRipple", direction: .above, weight: 2)
      + evidence.points("discVariation", direction: .above, weight: 1)
  }

  private static func traceSliderTravel() -> CamberServiceFault {
    CamberServiceFault(
      id: "sliderTravel", name: "Sticking caliper slider",
      complaint: "The car pulls to one side as the brakes come on.",
      repair: "Service the slider guides", minutes: 21, primary: "brakeSpread",
      corroboration: "sliderStroke",
      introduce: induceSliderTravel, rectify: restoreSliderTravel,
      evidence: substantiateSliderTravel)
  }

  private static func induceSliderTravel(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.sliderTravel, to: 8.2 - 4.8 * severity)
  }

  private static func restoreSliderTravel(_ rig: inout CamberServiceRig) {
    rig.set(.sliderTravel, to: 8.2)
  }

  private static func substantiateSliderTravel(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("brakeSpread", direction: .above, weight: 2)
      + evidence.points("sliderStroke", direction: .below, weight: 1)
  }

  private static func traceFluidCompliance() -> CamberServiceFault {
    CamberServiceFault(
      id: "fluidCompliance", name: "Aerated caliper circuit",
      complaint: "The pedal travels farther than expected on the first application.",
      repair: "Renew fluid in the affected circuit", minutes: 19, primary: "fluidYield",
      corroboration: "brakeSpread",
      introduce: induceFluidCompliance, rectify: restoreFluidCompliance,
      evidence: substantiateFluidCompliance)
  }

  private static func induceFluidCompliance(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.fluidCompliance, to: 0.21 + 0.51 * severity)
  }

  private static func restoreFluidCompliance(_ rig: inout CamberServiceRig) {
    rig.set(.fluidCompliance, to: 0.21)
  }

  private static func substantiateFluidCompliance(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("fluidYield", direction: .above, weight: 2)
      + evidence.points("brakeSpread", direction: .above, weight: 1)
  }

  private static func tracePadFriction() -> CamberServiceFault {
    CamberServiceFault(
      id: "padFriction", name: "Glazed pad surfaces",
      complaint: "Repeated stops require more pedal effort than the first test.",
      repair: "Replace and condition the pads", minutes: 26, primary: "padCoefficient",
      corroboration: "brakeSpread",
      introduce: inducePadFriction, rectify: restorePadFriction, evidence: substantiatePadFriction)
  }

  private static func inducePadFriction(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.padFriction, to: 0.42 - 0.18 * severity)
  }

  private static func restorePadFriction(_ rig: inout CamberServiceRig) {
    rig.set(.padFriction, to: 0.42)
  }

  private static func substantiatePadFriction(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("padCoefficient", direction: .below, weight: 2)
      + evidence.points("brakeSpread", direction: .above, weight: 1)
  }

  private static func traceBrakeReturn() -> CamberServiceFault {
    CamberServiceFault(
      id: "brakeReturn", name: "Slow caliper release",
      complaint: "One wheel stays warm after the brakes have been released.",
      repair: "Rebuild the return seal", minutes: 33, primary: "releaseLag",
      corroboration: "brakeSpread",
      introduce: induceBrakeReturn, rectify: restoreBrakeReturn, evidence: substantiateBrakeReturn)
  }

  private static func induceBrakeReturn(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.brakeReturn, to: 0.22 + 1.46 * severity)
  }

  private static func restoreBrakeReturn(_ rig: inout CamberServiceRig) {
    rig.set(.brakeReturn, to: 0.22)
  }

  private static func substantiateBrakeReturn(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("releaseLag", direction: .above, weight: 2)
      + evidence.points("brakeSpread", direction: .above, weight: 1)
  }

  private static func procedureDiscVariation() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "discVariation", name: "Disc thickness variation",
      operation: "Trace disc thickness around the full rotation on the fixture.", unit: "mm",
      limits: 0.003...0.013, decimals: 3, minutes: 4, read: measureDiscVariation)
  }

  private static func measureDiscVariation(_ rig: CamberServiceRig) -> Double {
    let reference = 0.008 + rig.thermalLoad * 0.0008
    return reference
      + 0.038 * rig.departure(.discThickness)
  }

  private static func procedureSliderStroke() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "sliderStroke", name: "Slider movement",
      operation: "Measure free caliper displacement over the commanded travel.", unit: "mm",
      limits: 7.2...9.2, decimals: 1, minutes: 3, read: measureSliderStroke)
  }

  private static func measureSliderStroke(_ rig: CamberServiceRig) -> Double {
    let reference = 8.2 + rig.referenceBias * 0.16
    return reference
      - 4.8 * rig.departure(.sliderTravel)
  }

  private static func procedureFluidYield() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "fluidYield", name: "Hydraulic compliance",
      operation: "Compare pedal displacement with the calibrated pressure step.", unit: "mm/bar",
      limits: 0.15...0.27, decimals: 2, minutes: 5, read: measureFluidYield)
  }

  private static func measureFluidYield(_ rig: CamberServiceRig) -> Double {
    let reference = 0.21 + rig.axleLoad * 0.0096
    return reference
      + 0.51 * rig.departure(.fluidCompliance)
  }

  private static func procedurePadCoefficient() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "padCoefficient", name: "Pad friction estimate",
      operation: "Compare measured roller torque at the reference clamping force.", unit: "ratio",
      limits: 0.37...0.47, decimals: 2, minutes: 4, read: measurePadCoefficient)
  }

  private static func measurePadCoefficient(_ rig: CamberServiceRig) -> Double {
    let reference = 0.42 + rig.thermalLoad * 0.008
    return reference
      - 0.18 * rig.departure(.padFriction)
  }

  private static func procedureReleaseLag() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "releaseLag", name: "Release time",
      operation: "Log the time from release command to zero clamp pressure.", unit: "s",
      limits: 0.12...0.32, decimals: 2, minutes: 3, read: measureReleaseLag)
  }

  private static func measureReleaseLag(_ rig: CamberServiceRig) -> Double {
    let reference = 0.22 + rig.referenceBias * 0.016
    return reference
      + 0.21 * rig.departure(.sliderTravel)
      + 1.46 * rig.departure(.brakeReturn)
  }

  private static func procedureBrakeSpread() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "brakeSpread", name: "Axle force difference",
      operation: "Compare simultaneous left and right roller force at the middle step.", unit: "%",
      limits: 1.0...7.0, decimals: 1, minutes: 6, read: measureBrakeSpread)
  }

  private static func measureBrakeSpread(_ rig: CamberServiceRig) -> Double {
    let reference = 4.0 + rig.axleLoad * 0.48
    return reference
      + 8.0 * rig.departure(.discThickness)
      + 19.0 * rig.departure(.sliderTravel)
      + 10.0 * rig.departure(.fluidCompliance)
      + 10.0 * rig.departure(.padFriction)
      + 9.0 * rig.departure(.brakeReturn)
  }

  private static func procedureTorqueRipple() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "torqueRipple", name: "Roller torque ripple",
      operation: "Record brake-force variation during a constant-pressure rotation.", unit: "%",
      limits: 1.0...5.0, decimals: 1, minutes: 5, read: measureTorqueRipple)
  }

  private static func measureTorqueRipple(_ rig: CamberServiceRig) -> Double {
    let reference = 3.0 + rig.thermalLoad * 0.32
    return reference
      + 16.0 * rig.departure(.discThickness)
      + 6.0 * rig.departure(.sliderTravel)
      + 5.0 * rig.departure(.brakeReturn)
  }

}

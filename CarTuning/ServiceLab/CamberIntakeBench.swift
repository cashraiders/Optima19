import Foundation

nonisolated enum CamberIntakeBench {
  static let station = CamberServiceStation(
    id: .intake, name: "Air path", symbol: "wind",
    brief: "Measure manifold sealing, metering, actuator travel and boost response.",
    faults: [
      traceChargeSeal(), traceAirRestriction(), traceWastegateTravel(), traceMeterBias(),
      traceThrottleTravel(),
    ],
    probes: [
      procedurePathLeak(), procedureAirboxLoss(), procedureGateStroke(), procedureFlowReference(),
      procedurePlateAngle(), procedureBoostOffset(), procedureFillDelay(),
    ])

  private static func traceChargeSeal() -> CamberServiceFault {
    CamberServiceFault(
      id: "chargeSeal", name: "Split charge coupler",
      complaint: "Boost arrives briefly, then the pull softens as the load builds.",
      repair: "Replace the charge coupler", minutes: 18, primary: "pathLeak",
      corroboration: "boostOffset",
      introduce: induceChargeSeal, rectify: restoreChargeSeal, evidence: substantiateChargeSeal)
  }

  private static func induceChargeSeal(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.chargeSeal, to: 0.98 - 0.32 * severity)
  }

  private static func restoreChargeSeal(_ rig: inout CamberServiceRig) {
    rig.set(.chargeSeal, to: 0.98)
  }

  private static func substantiateChargeSeal(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("pathLeak", direction: .above, weight: 2)
      + evidence.points("boostOffset", direction: .below, weight: 1)
  }

  private static func traceAirRestriction() -> CamberServiceFault {
    CamberServiceFault(
      id: "airRestriction", name: "Loaded intake element",
      complaint: "The car feels strong at low speed but runs out of breath on a long pull.",
      repair: "Replace the intake element", minutes: 13, primary: "airboxLoss",
      corroboration: "boostOffset",
      introduce: induceAirRestriction, rectify: restoreAirRestriction,
      evidence: substantiateAirRestriction)
  }

  private static func induceAirRestriction(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.airRestriction, to: 1.2 + 4.7 * severity)
  }

  private static func restoreAirRestriction(_ rig: inout CamberServiceRig) {
    rig.set(.airRestriction, to: 1.2)
  }

  private static func substantiateAirRestriction(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("airboxLoss", direction: .above, weight: 2)
      + evidence.points("boostOffset", direction: .below, weight: 1)
  }

  private static func traceWastegateTravel() -> CamberServiceFault {
    CamberServiceFault(
      id: "wastegateTravel", name: "Binding wastegate linkage",
      complaint: "Boost overshoots its target before the control system can settle it.",
      repair: "Rebuild the wastegate linkage", minutes: 34, primary: "boostOffset",
      corroboration: "gateStroke",
      introduce: induceWastegateTravel, rectify: restoreWastegateTravel,
      evidence: substantiateWastegateTravel)
  }

  private static func induceWastegateTravel(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.wastegateTravel, to: 9.5 - 5.4 * severity)
  }

  private static func restoreWastegateTravel(_ rig: inout CamberServiceRig) {
    rig.set(.wastegateTravel, to: 9.5)
  }

  private static func substantiateWastegateTravel(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("boostOffset", direction: .above, weight: 2)
      + evidence.points("gateStroke", direction: .below, weight: 1)
  }

  private static func traceMeterBias() -> CamberServiceFault {
    CamberServiceFault(
      id: "meterBias", name: "Biased airflow meter",
      complaint: "The airflow trace disagrees with repeatable roller torque.",
      repair: "Calibrate the airflow meter", minutes: 22, primary: "flowReference",
      corroboration: "boostOffset",
      introduce: induceMeterBias, rectify: restoreMeterBias, evidence: substantiateMeterBias)
  }

  private static func induceMeterBias(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.meterBias, to: 1.0 + 0.19 * severity)
  }

  private static func restoreMeterBias(_ rig: inout CamberServiceRig) {
    rig.set(.meterBias, to: 1.0)
  }

  private static func substantiateMeterBias(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("flowReference", direction: .above, weight: 2)
      + evidence.points("boostOffset", direction: .above, weight: 1)
  }

  private static func traceThrottleTravel() -> CamberServiceFault {
    CamberServiceFault(
      id: "throttleTravel", name: "Limited throttle travel",
      complaint: "Full pedal travel no longer produces the expected final surge.",
      repair: "Relearn the throttle endpoints", minutes: 19, primary: "plateAngle",
      corroboration: "boostOffset",
      introduce: induceThrottleTravel, rectify: restoreThrottleTravel,
      evidence: substantiateThrottleTravel)
  }

  private static func induceThrottleTravel(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.throttleTravel, to: 88.0 - 22.0 * severity)
  }

  private static func restoreThrottleTravel(_ rig: inout CamberServiceRig) {
    rig.set(.throttleTravel, to: 88.0)
  }

  private static func substantiateThrottleTravel(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("plateAngle", direction: .below, weight: 2)
      + evidence.points("boostOffset", direction: .below, weight: 1)
  }

  private static func procedurePathLeak() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "pathLeak", name: "Charge leakdown",
      operation: "Time the pressure drop across the isolated charge path.", unit: "kPa/s",
      limits: 0.2...1.0, decimals: 2, minutes: 4, read: measurePathLeak)
  }

  private static func measurePathLeak(_ rig: CamberServiceRig) -> Double {
    let reference = 0.6 + rig.thermalLoad * 0.064
    return reference
      + 4.9 * rig.departure(.chargeSeal)
  }

  private static func procedureAirboxLoss() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "airboxLoss", name: "Airbox depression",
      operation: "Read the downstream depression at the specified airflow.", unit: "kPa",
      limits: 0.7...1.7, decimals: 1, minutes: 3, read: measureAirboxLoss)
  }

  private static func measureAirboxLoss(_ rig: CamberServiceRig) -> Double {
    let reference = 1.2 + rig.referenceBias * 0.08
    return reference
      + 4.6 * rig.departure(.airRestriction)
  }

  private static func procedureGateStroke() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "gateStroke", name: "Wastegate travel",
      operation: "Sweep the actuator command between both calibrated stops.", unit: "mm",
      limits: 8.5...10.5, decimals: 1, minutes: 5, read: measureGateStroke)
  }

  private static func measureGateStroke(_ rig: CamberServiceRig) -> Double {
    let reference = 9.5 + rig.axleLoad * 0.16
    return reference
      - 5.3 * rig.departure(.wastegateTravel)
  }

  private static func procedureFlowReference() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "flowReference", name: "Airflow reference ratio",
      operation: "Compare indicated flow with the bench reference meter.", unit: "ratio",
      limits: 0.96...1.04, decimals: 2, minutes: 4, read: measureFlowReference)
  }

  private static func measureFlowReference(_ rig: CamberServiceRig) -> Double {
    let reference = 1.0 + rig.thermalLoad * 0.0064
    return reference
      + 0.19 * rig.departure(.meterBias)
  }

  private static func procedurePlateAngle() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "plateAngle", name: "Throttle angle",
      operation: "Read the position encoder at full commanded opening.", unit: "°",
      limits: 85.0...91.0, decimals: 1, minutes: 3, read: measurePlateAngle)
  }

  private static func measurePlateAngle(_ rig: CamberServiceRig) -> Double {
    let reference = 88.0 + rig.referenceBias * 0.48
    return reference
      - 22.0 * rig.departure(.throttleTravel)
  }

  private static func procedureBoostOffset() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "boostOffset", name: "Boost target error",
      operation: "Record manifold pressure minus target at the end of a ramp.", unit: "kPa",
      limits: -4.0...4.0, decimals: 1, minutes: 6, read: measureBoostOffset)
  }

  private static func measureBoostOffset(_ rig: CamberServiceRig) -> Double {
    let reference = 0.0 + rig.axleLoad * 0.64
    return reference
      - 19.0 * rig.departure(.chargeSeal)
      - 11.0 * rig.departure(.airRestriction)
      + 23.0 * rig.departure(.wastegateTravel)
      + 6.0 * rig.departure(.meterBias)
      - 15.0 * rig.departure(.throttleTravel)
  }

  private static func procedureFillDelay() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "fillDelay", name: "Manifold fill time",
      operation: "Time a step in manifold pressure after the intake opens.", unit: "ms",
      limits: 210.0...280.0, decimals: 0, minutes: 5, read: measureFillDelay)
  }

  private static func measureFillDelay(_ rig: CamberServiceRig) -> Double {
    let reference = 245.0 + rig.thermalLoad * 5.6
    return reference
      + 127.0 * rig.departure(.chargeSeal)
      + 89.0 * rig.departure(.airRestriction)
      + 119.0 * rig.departure(.throttleTravel)
  }

}

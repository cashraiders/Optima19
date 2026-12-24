import Foundation

nonisolated enum CamberFuelBench {
  static let station = CamberServiceStation(
    id: .fuel, name: "Fuel delivery", symbol: "fuelpump",
    brief: "Isolate supply, regulation, metering and injector behavior under repeatable demand.",
    faults: [
      tracePumpHead(), traceFilterDrop(), traceRegulatorReturn(), traceInjectorBalance(),
      traceCheckSeal(),
    ],
    probes: [
      procedureDeadhead(), procedureFilterDifferential(), procedureRailReference(),
      procedureInjectorSpread(), procedurePressureDecay(), procedureHighLoadRail(),
      procedureStartDelay(),
    ])

  private static func tracePumpHead() -> CamberServiceFault {
    CamberServiceFault(
      id: "pumpHead", name: "Tired supply pump",
      complaint: "The engine pulls smoothly at light demand and fades near the top of a run.",
      repair: "Fit the new supply pump", minutes: 36, primary: "deadhead",
      corroboration: "highLoadRail",
      introduce: inducePumpHead, rectify: restorePumpHead, evidence: substantiatePumpHead)
  }

  private static func inducePumpHead(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.pumpHead, to: 4.8 - 1.9 * severity)
  }

  private static func restorePumpHead(_ rig: inout CamberServiceRig) {
    rig.set(.pumpHead, to: 4.8)
  }

  private static func substantiatePumpHead(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("deadhead", direction: .below, weight: 2)
      + evidence.points("highLoadRail", direction: .below, weight: 1)
  }

  private static func traceFilterDrop() -> CamberServiceFault {
    CamberServiceFault(
      id: "filterDrop", name: "Restricted supply filter",
      complaint: "Power fades over several seconds of sustained demand.",
      repair: "Renew the supply filter", minutes: 15, primary: "filterDifferential",
      corroboration: "highLoadRail",
      introduce: induceFilterDrop, rectify: restoreFilterDrop, evidence: substantiateFilterDrop)
  }

  private static func induceFilterDrop(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.filterDrop, to: 0.16 + 0.96 * severity)
  }

  private static func restoreFilterDrop(_ rig: inout CamberServiceRig) {
    rig.set(.filterDrop, to: 0.16)
  }

  private static func substantiateFilterDrop(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("filterDifferential", direction: .above, weight: 2)
      + evidence.points("highLoadRail", direction: .below, weight: 1)
  }

  private static func traceRegulatorReturn() -> CamberServiceFault {
    CamberServiceFault(
      id: "regulatorReturn", name: "Sticking pressure regulator",
      complaint: "Fuel pressure stays high after the throttle closes.",
      repair: "Rebuild the return regulator", minutes: 32, primary: "railReference",
      corroboration: "highLoadRail",
      introduce: induceRegulatorReturn, rectify: restoreRegulatorReturn,
      evidence: substantiateRegulatorReturn)
  }

  private static func induceRegulatorReturn(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.regulatorReturn, to: 3.4 + 1.3 * severity)
  }

  private static func restoreRegulatorReturn(_ rig: inout CamberServiceRig) {
    rig.set(.regulatorReturn, to: 3.4)
  }

  private static func substantiateRegulatorReturn(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("railReference", direction: .above, weight: 2)
      + evidence.points("highLoadRail", direction: .above, weight: 1)
  }

  private static func traceInjectorBalance() -> CamberServiceFault {
    CamberServiceFault(
      id: "injectorBalance", name: "Uneven injector flow",
      complaint: "One cylinder contributes less torque during a gentle roll-on.",
      repair: "Balance the injector set", minutes: 39, primary: "injectorSpread",
      corroboration: "startDelay",
      introduce: induceInjectorBalance, rectify: restoreInjectorBalance,
      evidence: substantiateInjectorBalance)
  }

  private static func induceInjectorBalance(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.injectorBalance, to: 1.0 - 0.32 * severity)
  }

  private static func restoreInjectorBalance(_ rig: inout CamberServiceRig) {
    rig.set(.injectorBalance, to: 1.0)
  }

  private static func substantiateInjectorBalance(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("injectorSpread", direction: .above, weight: 2)
      + evidence.points("startDelay", direction: .above, weight: 1)
  }

  private static func traceCheckSeal() -> CamberServiceFault {
    CamberServiceFault(
      id: "checkSeal", name: "Leaking pump check valve",
      complaint: "A hot restart takes longer after the car sits for a short time.",
      repair: "Renew the outlet check valve", minutes: 24, primary: "pressureDecay",
      corroboration: "startDelay",
      introduce: induceCheckSeal, rectify: restoreCheckSeal, evidence: substantiateCheckSeal)
  }

  private static func induceCheckSeal(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.checkSeal, to: 0.96 - 0.43 * severity)
  }

  private static func restoreCheckSeal(_ rig: inout CamberServiceRig) {
    rig.set(.checkSeal, to: 0.96)
  }

  private static func substantiateCheckSeal(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("pressureDecay", direction: .above, weight: 2)
      + evidence.points("startDelay", direction: .above, weight: 1)
  }

  private static func procedureDeadhead() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "deadhead", name: "Pump headroom",
      operation: "Read the isolated supply fixture at rated pump speed.", unit: "bar",
      limits: 4.4...5.2, decimals: 2, minutes: 4, read: measureDeadhead)
  }

  private static func measureDeadhead(_ rig: CamberServiceRig) -> Double {
    let reference = 4.8 + rig.thermalLoad * 0.064
    return reference
      - 1.9 * rig.departure(.pumpHead)
  }

  private static func procedureFilterDifferential() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "filterDifferential", name: "Filter differential",
      operation: "Compare upstream and downstream transducers at steady flow.", unit: "bar",
      limits: 0.08...0.24, decimals: 2, minutes: 3, read: measureFilterDifferential)
  }

  private static func measureFilterDifferential(_ rig: CamberServiceRig) -> Double {
    let reference = 0.16 + rig.referenceBias * 0.0128
    return reference
      + 0.97 * rig.departure(.filterDrop)
  }

  private static func procedureRailReference() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "railReference", name: "Rail reference",
      operation: "Sample the regulator set point with the rail on the fixture.", unit: "bar",
      limits: 3.2...3.6, decimals: 2, minutes: 5, read: measureRailReference)
  }

  private static func measureRailReference(_ rig: CamberServiceRig) -> Double {
    let reference = 3.4 + rig.axleLoad * 0.032
    return reference
      - 0.14 * rig.departure(.pumpHead)
      + 1.3 * rig.departure(.regulatorReturn)
  }

  private static func procedureInjectorSpread() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "injectorSpread", name: "Injector spread",
      operation: "Collect equal-duration injector pulses and compare delivered volume.", unit: "%",
      limits: 1.0...5.0, decimals: 1, minutes: 4, read: measureInjectorSpread)
  }

  private static func measureInjectorSpread(_ rig: CamberServiceRig) -> Double {
    let reference = 3.0 + rig.thermalLoad * 0.32
    return reference
      + 22.0 * rig.departure(.injectorBalance)
  }

  private static func procedurePressureDecay() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "pressureDecay", name: "Residual pressure loss",
      operation: "Record the drop after the simulated pump switches off.", unit: "bar",
      limits: 0.05...0.25, decimals: 2, minutes: 3, read: measurePressureDecay)
  }

  private static func measurePressureDecay(_ rig: CamberServiceRig) -> Double {
    let reference = 0.15 + rig.referenceBias * 0.016
    return reference
      + 0.16 * rig.departure(.regulatorReturn)
      + 1.65 * rig.departure(.checkSeal)
  }

  private static func procedureHighLoadRail() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "highLoadRail", name: "High-load rail pressure",
      operation: "Step demand to the upper calibrated roller load and read the rail.", unit: "bar",
      limits: 3.0...3.6, decimals: 2, minutes: 6, read: measureHighLoadRail)
  }

  private static func measureHighLoadRail(_ rig: CamberServiceRig) -> Double {
    let reference = 3.3 + rig.axleLoad * 0.048
    return reference
      - 1.18 * rig.departure(.pumpHead)
      - 0.95 * rig.departure(.filterDrop)
      + 1.1 * rig.departure(.regulatorReturn)
  }

  private static func procedureStartDelay() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "startDelay", name: "Restart delay",
      operation: "Time rail recovery from the hot-restart command.", unit: "s",
      limits: 0.6...1.4, decimals: 2, minutes: 5, read: measureStartDelay)
  }

  private static func measureStartDelay(_ rig: CamberServiceRig) -> Double {
    let reference = 1.0 + rig.thermalLoad * 0.064
    return reference
      + 1.2 * rig.departure(.pumpHead)
      + 0.9 * rig.departure(.filterDrop)
      + 0.6 * rig.departure(.injectorBalance)
      + 2.3 * rig.departure(.checkSeal)
  }

}

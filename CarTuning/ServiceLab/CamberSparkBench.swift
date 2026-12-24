import Foundation

nonisolated enum CamberSparkBench {
  static let station = CamberServiceStation(
    id: .spark, name: "Ignition bench", symbol: "waveform.path.ecg",
    brief: "Distinguish coil charging, insulation, synchronization and plug behavior.",
    faults: [
      traceCoilEnergy(), tracePlugGap(), traceBootInsulation(), traceCrankJitter(),
      traceDwellTime(),
    ],
    probes: [
      procedureCoilStored(), procedureGapOptical(), procedureBootLeakage(),
      procedureTriggerScatter(), procedureDwellPulse(), procedureFireDemand(),
      procedureMissCounter(),
    ])

  private static func traceCoilEnergy() -> CamberServiceFault {
    CamberServiceFault(
      id: "coilEnergy", name: "Weak coil winding",
      complaint: "The engine drops a beat when cylinder load rises.",
      repair: "Replace the weak coil cassette", minutes: 31, primary: "missCounter",
      corroboration: "coilStored",
      introduce: induceCoilEnergy, rectify: restoreCoilEnergy, evidence: substantiateCoilEnergy)
  }

  private static func induceCoilEnergy(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.coilEnergy, to: 58.0 - 29.0 * severity)
  }

  private static func restoreCoilEnergy(_ rig: inout CamberServiceRig) {
    rig.set(.coilEnergy, to: 58.0)
  }

  private static func substantiateCoilEnergy(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("missCounter", direction: .above, weight: 2)
      + evidence.points("coilStored", direction: .below, weight: 1)
  }

  private static func tracePlugGap() -> CamberServiceFault {
    CamberServiceFault(
      id: "plugGap", name: "Excessive plug gap",
      complaint: "A sharp hesitation appears only at the hardest part of the pull.",
      repair: "Fit a matched plug set", minutes: 17, primary: "missCounter",
      corroboration: "gapOptical",
      introduce: inducePlugGap, rectify: restorePlugGap, evidence: substantiatePlugGap)
  }

  private static func inducePlugGap(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.plugGap, to: 0.85 + 0.53 * severity)
  }

  private static func restorePlugGap(_ rig: inout CamberServiceRig) {
    rig.set(.plugGap, to: 0.85)
  }

  private static func substantiatePlugGap(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("missCounter", direction: .above, weight: 2)
      + evidence.points("gapOptical", direction: .above, weight: 1)
  }

  private static func traceBootInsulation() -> CamberServiceFault {
    CamberServiceFault(
      id: "bootInsulation", name: "Leaking coil boot",
      complaint: "A damp-session simulation produces a rough idle.",
      repair: "Renew the insulated boot set", minutes: 14, primary: "bootLeakage",
      corroboration: "missCounter",
      introduce: induceBootInsulation, rectify: restoreBootInsulation,
      evidence: substantiateBootInsulation)
  }

  private static func induceBootInsulation(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.bootInsulation, to: 0.97 - 0.41 * severity)
  }

  private static func restoreBootInsulation(_ rig: inout CamberServiceRig) {
    rig.set(.bootInsulation, to: 0.97)
  }

  private static func substantiateBootInsulation(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("bootLeakage", direction: .above, weight: 2)
      + evidence.points("missCounter", direction: .above, weight: 1)
  }

  private static func traceCrankJitter() -> CamberServiceFault {
    CamberServiceFault(
      id: "crankJitter", name: "Unstable crank pickup",
      complaint: "The tachometer trace briefly scatters during a steady run.",
      repair: "Align the crank pickup assembly", minutes: 25, primary: "triggerScatter",
      corroboration: "missCounter",
      introduce: induceCrankJitter, rectify: restoreCrankJitter, evidence: substantiateCrankJitter)
  }

  private static func induceCrankJitter(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.crankJitter, to: 0.35 + 2.75 * severity)
  }

  private static func restoreCrankJitter(_ rig: inout CamberServiceRig) {
    rig.set(.crankJitter, to: 0.35)
  }

  private static func substantiateCrankJitter(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("triggerScatter", direction: .above, weight: 2)
      + evidence.points("missCounter", direction: .above, weight: 1)
  }

  private static func traceDwellTime() -> CamberServiceFault {
    CamberServiceFault(
      id: "dwellTime", name: "Short dwell command",
      complaint: "All four ignition traces weaken as speed rises.",
      repair: "Restore the ignition dwell calibration", minutes: 18, primary: "missCounter",
      corroboration: "dwellPulse",
      introduce: induceDwellTime, rectify: restoreDwellTime, evidence: substantiateDwellTime)
  }

  private static func induceDwellTime(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.dwellTime, to: 3.1 - 1.3 * severity)
  }

  private static func restoreDwellTime(_ rig: inout CamberServiceRig) {
    rig.set(.dwellTime, to: 3.1)
  }

  private static func substantiateDwellTime(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("missCounter", direction: .above, weight: 2)
      + evidence.points("dwellPulse", direction: .below, weight: 1)
  }

  private static func procedureCoilStored() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "coilStored", name: "Stored coil energy",
      operation: "Compare the tested coil with the charged reference winding.", unit: "mJ",
      limits: 52.0...64.0, decimals: 1, minutes: 4, read: measureCoilStored)
  }

  private static func measureCoilStored(_ rig: CamberServiceRig) -> Double {
    let reference = 58.0 + rig.thermalLoad * 0.96
    return reference
      - 31.0 * rig.departure(.coilEnergy)
      - 9.0 * rig.departure(.dwellTime)
  }

  private static func procedureGapOptical() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "gapOptical", name: "Plug spacing",
      operation: "Read the optical reference on the removed plug fixture.", unit: "mm",
      limits: 0.75...0.95, decimals: 2, minutes: 3, read: measureGapOptical)
  }

  private static func measureGapOptical(_ rig: CamberServiceRig) -> Double {
    let reference = 0.85 + rig.referenceBias * 0.016
    return reference
      + 0.52 * rig.departure(.plugGap)
  }

  private static func procedureBootLeakage() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "bootLeakage", name: "Boot leakage",
      operation: "Apply the simulated damp-condition insulation test.", unit: "µA",
      limits: 0.1...0.7, decimals: 2, minutes: 5, read: measureBootLeakage)
  }

  private static func measureBootLeakage(_ rig: CamberServiceRig) -> Double {
    let reference = 0.4 + rig.axleLoad * 0.048
    return reference
      + 4.3 * rig.departure(.bootInsulation)
  }

  private static func procedureTriggerScatter() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "triggerScatter", name: "Trigger scatter",
      operation: "Compare successive reference edges on the encoder trace.", unit: "°",
      limits: 0.1...0.6, decimals: 2, minutes: 4, read: measureTriggerScatter)
  }

  private static func measureTriggerScatter(_ rig: CamberServiceRig) -> Double {
    let reference = 0.35 + rig.thermalLoad * 0.04
    return reference
      + 2.7 * rig.departure(.crankJitter)
  }

  private static func procedureDwellPulse() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "dwellPulse", name: "Primary dwell",
      operation: "Capture the commanded pulse width at bench speed.", unit: "ms",
      limits: 2.8...3.4, decimals: 2, minutes: 3, read: measureDwellPulse)
  }

  private static func measureDwellPulse(_ rig: CamberServiceRig) -> Double {
    let reference = 3.1 + rig.referenceBias * 0.048
    return reference
      - 1.27 * rig.departure(.dwellTime)
  }

  private static func procedureFireDemand() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "fireDemand", name: "Firing voltage",
      operation: "Read the secondary trace during a simulated high-load ignition event.",
      unit: "kV",
      limits: 10.0...14.0, decimals: 1, minutes: 6, read: measureFireDemand)
  }

  private static func measureFireDemand(_ rig: CamberServiceRig) -> Double {
    let reference = 12.0 + rig.axleLoad * 0.32
    return reference
      - 2.6 * rig.departure(.coilEnergy)
      + 6.5 * rig.departure(.plugGap)
      - 4.9 * rig.departure(.bootInsulation)
  }

  private static func procedureMissCounter() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "missCounter", name: "Missed combustion events",
      operation: "Count missing events over one standardized loaded sweep.", unit: "/100",
      limits: 0.0...2.0, decimals: 1, minutes: 5, read: measureMissCounter)
  }

  private static func measureMissCounter(_ rig: CamberServiceRig) -> Double {
    let reference = 1.0 + rig.thermalLoad * 0.16
    return reference
      + 8.0 * rig.departure(.coilEnergy)
      + 6.0 * rig.departure(.plugGap)
      + 9.0 * rig.departure(.bootInsulation)
      + 6.0 * rig.departure(.crankJitter)
      + 7.0 * rig.departure(.dwellTime)
  }

}

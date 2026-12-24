import Foundation

nonisolated enum CamberRideBench {
  static let station = CamberServiceStation(
    id: .ride, name: "Suspension shaker", symbol: "waveform.path",
    brief: "Compare wheel travel, oscillation, corner loading and bushing movement.",
    faults: [
      traceReboundForce(), traceSpringHeight(), traceBushFlex(), traceBumpClearance(),
      traceLinkSlack(),
    ],
    probes: [
      procedureReboundDyno(), procedureRideDatum(), procedureBushMotion(), procedureBumpStroke(),
      procedureLinkFreeplay(), procedureSettleTime(), procedureCrossImpact(),
    ])

  private static func traceReboundForce() -> CamberServiceFault {
    CamberServiceFault(
      id: "reboundForce", name: "Weak rebound damper",
      complaint: "The front corner continues to bounce after a single road input.",
      repair: "Replace the rebound damper", minutes: 38, primary: "settleTime",
      corroboration: "reboundDyno",
      introduce: induceReboundForce, rectify: restoreReboundForce,
      evidence: substantiateReboundForce)
  }

  private static func induceReboundForce(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.reboundForce, to: 1580.0 - 740.0 * severity)
  }

  private static func restoreReboundForce(_ rig: inout CamberServiceRig) {
    rig.set(.reboundForce, to: 1580.0)
  }

  private static func substantiateReboundForce(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("settleTime", direction: .above, weight: 2)
      + evidence.points("reboundDyno", direction: .below, weight: 1)
  }

  private static func traceSpringHeight() -> CamberServiceFault {
    CamberServiceFault(
      id: "springHeight", name: "Settled corner spring",
      complaint: "The car sits unevenly on the setup pad with a normal load.",
      repair: "Replace the matched spring pair", minutes: 30, primary: "rideDatum",
      corroboration: "crossImpact",
      introduce: induceSpringHeight, rectify: restoreSpringHeight,
      evidence: substantiateSpringHeight)
  }

  private static func induceSpringHeight(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.springHeight, to: 147.0 - 21.0 * severity)
  }

  private static func restoreSpringHeight(_ rig: inout CamberServiceRig) {
    rig.set(.springHeight, to: 147.0)
  }

  private static func substantiateSpringHeight(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("rideDatum", direction: .below, weight: 2)
      + evidence.points("crossImpact", direction: .above, weight: 1)
  }

  private static func traceBushFlex() -> CamberServiceFault {
    CamberServiceFault(
      id: "bushFlex", name: "Worn control-arm bush",
      complaint: "The front axle moves fore and aft during a sharp change in load.",
      repair: "Renew the control-arm bush", minutes: 25, primary: "bushMotion",
      corroboration: "settleTime",
      introduce: induceBushFlex, rectify: restoreBushFlex, evidence: substantiateBushFlex)
  }

  private static func induceBushFlex(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.bushFlex, to: 1.1 + 3.7 * severity)
  }

  private static func restoreBushFlex(_ rig: inout CamberServiceRig) {
    rig.set(.bushFlex, to: 1.1)
  }

  private static func substantiateBushFlex(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("bushMotion", direction: .above, weight: 2)
      + evidence.points("settleTime", direction: .above, weight: 1)
  }

  private static func traceBumpClearance() -> CamberServiceFault {
    CamberServiceFault(
      id: "bumpClearance", name: "Short bump-stop clearance",
      complaint: "A hard impact appears suddenly near the end of suspension travel.",
      repair: "Correct the stop and spacer stack", minutes: 18, primary: "crossImpact",
      corroboration: "bumpStroke",
      introduce: induceBumpClearance, rectify: restoreBumpClearance,
      evidence: substantiateBumpClearance)
  }

  private static func induceBumpClearance(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.bumpClearance, to: 43.0 - 21.0 * severity)
  }

  private static func restoreBumpClearance(_ rig: inout CamberServiceRig) {
    rig.set(.bumpClearance, to: 43.0)
  }

  private static func substantiateBumpClearance(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("crossImpact", direction: .above, weight: 2)
      + evidence.points("bumpStroke", direction: .below, weight: 1)
  }

  private static func traceLinkSlack() -> CamberServiceFault {
    CamberServiceFault(
      id: "linkSlack", name: "Worn anti-roll link",
      complaint: "A rattle occurs on alternating wheel inputs but fades on smooth pavement.",
      repair: "Replace the anti-roll link", minutes: 17, primary: "linkFreeplay",
      corroboration: "crossImpact",
      introduce: induceLinkSlack, rectify: restoreLinkSlack, evidence: substantiateLinkSlack)
  }

  private static func induceLinkSlack(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.linkSlack, to: 0.35 + 2.35 * severity)
  }

  private static func restoreLinkSlack(_ rig: inout CamberServiceRig) {
    rig.set(.linkSlack, to: 0.35)
  }

  private static func substantiateLinkSlack(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("linkFreeplay", direction: .above, weight: 2)
      + evidence.points("crossImpact", direction: .above, weight: 1)
  }

  private static func procedureReboundDyno() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "reboundDyno", name: "Rebound force",
      operation: "Read force at the marked shaft velocity on the test fixture.", unit: "N",
      limits: 1450.0...1710.0, decimals: 0, minutes: 4, read: measureReboundDyno)
  }

  private static func measureReboundDyno(_ rig: CamberServiceRig) -> Double {
    let reference = 1580.0 + rig.thermalLoad * 20.8
    return reference
      - 735.0 * rig.departure(.reboundForce)
  }

  private static func procedureRideDatum() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "rideDatum", name: "Loaded corner height",
      operation: "Measure the fixed datum with the standard ballast in place.", unit: "mm",
      limits: 142.0...152.0, decimals: 1, minutes: 3, read: measureRideDatum)
  }

  private static func measureRideDatum(_ rig: CamberServiceRig) -> Double {
    let reference = 147.0 + rig.referenceBias * 0.8
    return reference
      - 21.0 * rig.departure(.springHeight)
  }

  private static func procedureBushMotion() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "bushMotion", name: "Bushing displacement",
      operation: "Apply the test fore-aft load and log joint displacement.", unit: "mm",
      limits: 0.6...1.6, decimals: 1, minutes: 5, read: measureBushMotion)
  }

  private static func measureBushMotion(_ rig: CamberServiceRig) -> Double {
    let reference = 1.1 + rig.axleLoad * 0.08
    return reference
      + 3.65 * rig.departure(.bushFlex)
  }

  private static func procedureBumpStroke() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "bumpStroke", name: "Free bump travel",
      operation: "Compress the corner until the stop first engages.", unit: "mm",
      limits: 38.0...48.0, decimals: 1, minutes: 4, read: measureBumpStroke)
  }

  private static func measureBumpStroke(_ rig: CamberServiceRig) -> Double {
    let reference = 43.0 + rig.thermalLoad * 0.8
    return reference
      - 9.0 * rig.departure(.springHeight)
      - 21.0 * rig.departure(.bumpClearance)
  }

  private static func procedureLinkFreeplay() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "linkFreeplay", name: "Link free play",
      operation: "Alternate a small roll input and read linkage take-up.", unit: "mm",
      limits: 0.1...0.6, decimals: 2, minutes: 3, read: measureLinkFreeplay)
  }

  private static func measureLinkFreeplay(_ rig: CamberServiceRig) -> Double {
    let reference = 0.35 + rig.referenceBias * 0.04
    return reference
      + 2.35 * rig.departure(.linkSlack)
  }

  private static func procedureSettleTime() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "settleTime", name: "Body settling time",
      operation: "Apply one shaker pulse and time the return to the reference band.", unit: "s",
      limits: 0.65...1.05, decimals: 2, minutes: 6, read: measureSettleTime)
  }

  private static func measureSettleTime(_ rig: CamberServiceRig) -> Double {
    let reference = 0.85 + rig.axleLoad * 0.032
    return reference
      + 1.37 * rig.departure(.reboundForce)
      + 0.33 * rig.departure(.springHeight)
      + 0.5 * rig.departure(.bushFlex)
  }

  private static func procedureCrossImpact() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "crossImpact", name: "Cross-axle response",
      operation: "Compare the peak body acceleration from alternating plate inputs.", unit: "g",
      limits: 0.16...0.28, decimals: 2, minutes: 5, read: measureCrossImpact)
  }

  private static func measureCrossImpact(_ rig: CamberServiceRig) -> Double {
    let reference = 0.22 + rig.thermalLoad * 0.0096
    return reference
      + 0.16 * rig.departure(.reboundForce)
      + 0.17 * rig.departure(.springHeight)
      + 0.15 * rig.departure(.bushFlex)
      + 0.36 * rig.departure(.bumpClearance)
      + 0.28 * rig.departure(.linkSlack)
  }

}

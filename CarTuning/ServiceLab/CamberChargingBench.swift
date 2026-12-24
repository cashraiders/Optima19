import Foundation

nonisolated enum CamberChargingBench {
  static let station = CamberServiceStation(
    id: .charging, name: "Charging circuit", symbol: "bolt.car",
    brief:
      "Compare energy storage, regulator response and voltage loss under stepped current loads.",
    faults: [
      traceBatteryCapacity(), traceRegulatorSetpoint(), traceEarthResistance(), traceBeltTraction(),
      traceRectifierRipple(),
    ],
    probes: [
      procedureReserveLoad(), procedureSetVoltage(), procedureEarthDrop(), procedureDriveSlip(),
      procedureRippleScan(), procedureCrankMinimum(), procedureLoadedCurrent(),
    ])

  private static func traceBatteryCapacity() -> CamberServiceFault {
    CamberServiceFault(
      id: "batteryCapacity", name: "Low battery reserve",
      complaint: "The first simulated start is brisk, but a second start slows to a crawl.",
      repair: "Fit a matched battery pack", minutes: 26, primary: "reserveLoad",
      corroboration: "crankMinimum",
      introduce: induceBatteryCapacity, rectify: restoreBatteryCapacity,
      evidence: substantiateBatteryCapacity)
  }

  private static func induceBatteryCapacity(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.batteryCapacity, to: 62.0 - 36.0 * severity)
  }

  private static func restoreBatteryCapacity(_ rig: inout CamberServiceRig) {
    rig.set(.batteryCapacity, to: 62.0)
  }

  private static func substantiateBatteryCapacity(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("reserveLoad", direction: .below, weight: 2)
      + evidence.points("crankMinimum", direction: .below, weight: 1)
  }

  private static func traceRegulatorSetpoint() -> CamberServiceFault {
    CamberServiceFault(
      id: "regulatorSetpoint", name: "Drifting regulator reference",
      complaint: "The warning lamp flickers when electrical loads switch off.",
      repair: "Replace the regulator module", minutes: 35, primary: "setVoltage",
      corroboration: "loadedCurrent",
      introduce: induceRegulatorSetpoint, rectify: restoreRegulatorSetpoint,
      evidence: substantiateRegulatorSetpoint)
  }

  private static func induceRegulatorSetpoint(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.regulatorSetpoint, to: 14.2 + 1.5 * severity)
  }

  private static func restoreRegulatorSetpoint(_ rig: inout CamberServiceRig) {
    rig.set(.regulatorSetpoint, to: 14.2)
  }

  private static func substantiateRegulatorSetpoint(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("setVoltage", direction: .above, weight: 2)
      + evidence.points("loadedCurrent", direction: .above, weight: 1)
  }

  private static func traceEarthResistance() -> CamberServiceFault {
    CamberServiceFault(
      id: "earthResistance", name: "High-resistance earth strap",
      complaint: "The instruments dim while cranking even after a charge.",
      repair: "Renew the engine earth strap", minutes: 16, primary: "earthDrop",
      corroboration: "crankMinimum",
      introduce: induceEarthResistance, rectify: restoreEarthResistance,
      evidence: substantiateEarthResistance)
  }

  private static func induceEarthResistance(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.earthResistance, to: 0.003 + 0.026 * severity)
  }

  private static func restoreEarthResistance(_ rig: inout CamberServiceRig) {
    rig.set(.earthResistance, to: 0.003)
  }

  private static func substantiateEarthResistance(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("earthDrop", direction: .above, weight: 2)
      + evidence.points("crankMinimum", direction: .below, weight: 1)
  }

  private static func traceBeltTraction() -> CamberServiceFault {
    CamberServiceFault(
      id: "beltTraction", name: "Slipping alternator drive",
      complaint: "Charging falls away as electrical demand rises at low revs.",
      repair: "Renew and tension the drive belt", minutes: 22, primary: "driveSlip",
      corroboration: "loadedCurrent",
      introduce: induceBeltTraction, rectify: restoreBeltTraction,
      evidence: substantiateBeltTraction)
  }

  private static func induceBeltTraction(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.beltTraction, to: 0.97 - 0.35 * severity)
  }

  private static func restoreBeltTraction(_ rig: inout CamberServiceRig) {
    rig.set(.beltTraction, to: 0.97)
  }

  private static func substantiateBeltTraction(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("driveSlip", direction: .above, weight: 2)
      + evidence.points("loadedCurrent", direction: .below, weight: 1)
  }

  private static func traceRectifierRipple() -> CamberServiceFault {
    CamberServiceFault(
      id: "rectifierRipple", name: "Open rectifier phase",
      complaint: "A repeating buzz appears in the instruments with the engine running.",
      repair: "Replace the rectifier bridge", minutes: 38, primary: "rippleScan",
      corroboration: "loadedCurrent",
      introduce: induceRectifierRipple, rectify: restoreRectifierRipple,
      evidence: substantiateRectifierRipple)
  }

  private static func induceRectifierRipple(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.rectifierRipple, to: 0.05 + 0.36 * severity)
  }

  private static func restoreRectifierRipple(_ rig: inout CamberServiceRig) {
    rig.set(.rectifierRipple, to: 0.05)
  }

  private static func substantiateRectifierRipple(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("rippleScan", direction: .above, weight: 2)
      + evidence.points("loadedCurrent", direction: .below, weight: 1)
  }

  private static func procedureReserveLoad() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "reserveLoad", name: "Reserve capacity",
      operation: "Discharge the virtual battery against its rated bench load.", unit: "Ah",
      limits: 57.0...67.0, decimals: 1, minutes: 4, read: measureReserveLoad)
  }

  private static func measureReserveLoad(_ rig: CamberServiceRig) -> Double {
    let reference = 62.0 + rig.thermalLoad * 0.8
    return reference
      - 36.0 * rig.departure(.batteryCapacity)
  }

  private static func procedureSetVoltage() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "setVoltage", name: "Regulated voltage",
      operation: "Compare the output reference with the battery isolated on the rig.", unit: "V",
      limits: 13.9...14.5, decimals: 2, minutes: 3, read: measureSetVoltage)
  }

  private static func measureSetVoltage(_ rig: CamberServiceRig) -> Double {
    let reference = 14.2 + rig.referenceBias * 0.048
    return reference
      + 1.55 * rig.departure(.regulatorSetpoint)
      - 0.42 * rig.departure(.rectifierRipple)
  }

  private static func procedureEarthDrop() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "earthDrop", name: "Earth-side drop",
      operation: "Apply the current pulse and compare both ends of the earth path.", unit: "V",
      limits: 0.06...0.14, decimals: 2, minutes: 5, read: measureEarthDrop)
  }

  private static func measureEarthDrop(_ rig: CamberServiceRig) -> Double {
    let reference = 0.1 + rig.axleLoad * 0.0064
    return reference
      + 0.67 * rig.departure(.earthResistance)
  }

  private static func procedureDriveSlip() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "driveSlip", name: "Drive slip",
      operation: "Compare pulley and alternator tachometer traces at a stepped demand.", unit: "%",
      limits: 0.0...4.0, decimals: 1, minutes: 4, read: measureDriveSlip)
  }

  private static func measureDriveSlip(_ rig: CamberServiceRig) -> Double {
    let reference = 2.0 + rig.thermalLoad * 0.32
    return reference
      + 17.0 * rig.departure(.beltTraction)
  }

  private static func procedureRippleScan() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "rippleScan", name: "Rectifier ripple",
      operation: "Capture the alternating component of the output waveform.", unit: "V",
      limits: 0.02...0.1, decimals: 2, minutes: 3, read: measureRippleScan)
  }

  private static func measureRippleScan(_ rig: CamberServiceRig) -> Double {
    let reference = 0.06 + rig.referenceBias * 0.0064
    return reference
      + 0.38 * rig.departure(.rectifierRipple)
  }

  private static func procedureCrankMinimum() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "crankMinimum", name: "Cranking minimum",
      operation: "Sample the lowest bus voltage during a repeat start cycle.", unit: "V",
      limits: 10.1...11.5, decimals: 1, minutes: 6, read: measureCrankMinimum)
  }

  private static func measureCrankMinimum(_ rig: CamberServiceRig) -> Double {
    let reference = 10.8 + rig.axleLoad * 0.112
    return reference
      - 2.1 * rig.departure(.batteryCapacity)
      - 1.6 * rig.departure(.earthResistance)
  }

  private static func procedureLoadedCurrent() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "loadedCurrent", name: "Loaded current",
      operation: "Sweep the load bank and log delivered current at the top step.", unit: "A",
      limits: 77.0...91.0, decimals: 1, minutes: 5, read: measureLoadedCurrent)
  }

  private static func measureLoadedCurrent(_ rig: CamberServiceRig) -> Double {
    let reference = 84.0 + rig.thermalLoad * 1.12
    return reference
      + 15.0 * rig.departure(.regulatorSetpoint)
      - 10.0 * rig.departure(.earthResistance)
      - 30.0 * rig.departure(.beltTraction)
      - 23.0 * rig.departure(.rectifierRipple)
  }

}

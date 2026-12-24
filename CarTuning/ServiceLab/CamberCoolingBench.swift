import Foundation

nonisolated enum CamberCoolingBench {
  static let station = CamberServiceStation(
    id: .cooling, name: "Thermal control", symbol: "thermometer.medium",
    brief: "Trace coolant flow, pressure and heat rejection through a controlled warm-up.",
    faults: [
      traceRadiatorArea(), traceThermostatTravel(), tracePumpFlow(), traceCapPressure(),
      traceFanSpeed(),
    ],
    probes: [
      procedureHotOutlet(), procedureValveLift(), procedureJacketFlow(), procedureCapRelease(),
      procedureFanTach(), procedureIdleSoak(), procedureCoreSpread(),
    ])

  private static func traceRadiatorArea() -> CamberServiceFault {
    CamberServiceFault(
      id: "radiatorArea", name: "Restricted radiator core",
      complaint: "The temperature rises on sustained climbs and takes a long time to recover.",
      repair: "Recirculate the core on the flushing bench", minutes: 32, primary: "coreSpread",
      corroboration: "hotOutlet",
      introduce: induceRadiatorArea, rectify: restoreRadiatorArea,
      evidence: substantiateRadiatorArea)
  }

  private static func induceRadiatorArea(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.radiatorArea, to: 0.94 - 0.46 * severity)
  }

  private static func restoreRadiatorArea(_ rig: inout CamberServiceRig) {
    rig.set(.radiatorArea, to: 0.94)
  }

  private static func substantiateRadiatorArea(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("coreSpread", direction: .above, weight: 2)
      + evidence.points("hotOutlet", direction: .above, weight: 1)
  }

  private static func traceThermostatTravel() -> CamberServiceFault {
    CamberServiceFault(
      id: "thermostatTravel", name: "Short thermostat travel",
      complaint: "The needle rises sharply just after the first warm-up cycle.",
      repair: "Replace and index the thermostat cartridge", minutes: 21, primary: "valveLift",
      corroboration: "hotOutlet",
      introduce: induceThermostatTravel, rectify: restoreThermostatTravel,
      evidence: substantiateThermostatTravel)
  }

  private static func induceThermostatTravel(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.thermostatTravel, to: 9.0 - 4.8 * severity)
  }

  private static func restoreThermostatTravel(_ rig: inout CamberServiceRig) {
    rig.set(.thermostatTravel, to: 9.0)
  }

  private static func substantiateThermostatTravel(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("valveLift", direction: .below, weight: 2)
      + evidence.points("hotOutlet", direction: .above, weight: 1)
  }

  private static func tracePumpFlow() -> CamberServiceFault {
    CamberServiceFault(
      id: "pumpFlow", name: "Worn water-pump impeller",
      complaint: "The heater output and engine temperature fluctuate during the warm lap.",
      repair: "Rebuild the impeller assembly", minutes: 44, primary: "jacketFlow",
      corroboration: "hotOutlet",
      introduce: inducePumpFlow, rectify: restorePumpFlow, evidence: substantiatePumpFlow)
  }

  private static func inducePumpFlow(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.pumpFlow, to: 71.0 - 32.0 * severity)
  }

  private static func restorePumpFlow(_ rig: inout CamberServiceRig) {
    rig.set(.pumpFlow, to: 71.0)
  }

  private static func substantiatePumpFlow(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("jacketFlow", direction: .below, weight: 2)
      + evidence.points("hotOutlet", direction: .above, weight: 1)
  }

  private static func traceCapPressure() -> CamberServiceFault {
    CamberServiceFault(
      id: "capPressure", name: "Weak pressure-cap spring",
      complaint: "The expansion bottle overfills near the end of a hot session.",
      repair: "Replace the pressure cap", minutes: 12, primary: "capRelease",
      corroboration: "idleSoak",
      introduce: induceCapPressure, rectify: restoreCapPressure, evidence: substantiateCapPressure)
  }

  private static func induceCapPressure(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.capPressure, to: 118.0 - 42.0 * severity)
  }

  private static func restoreCapPressure(_ rig: inout CamberServiceRig) {
    rig.set(.capPressure, to: 118.0)
  }

  private static func substantiateCapPressure(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("capRelease", direction: .below, weight: 2)
      + evidence.points("idleSoak", direction: .above, weight: 1)
  }

  private static func traceFanSpeed() -> CamberServiceFault {
    CamberServiceFault(
      id: "fanSpeed", name: "Slow cooling fan",
      complaint: "The temperature rises in the staging queue and settles once moving.",
      repair: "Replace the fan motor pack", minutes: 28, primary: "fanTach",
      corroboration: "idleSoak",
      introduce: induceFanSpeed, rectify: restoreFanSpeed, evidence: substantiateFanSpeed)
  }

  private static func induceFanSpeed(_ rig: inout CamberServiceRig, severity: Double) {
    rig.set(.fanSpeed, to: 2150.0 - 900.0 * severity)
  }

  private static func restoreFanSpeed(_ rig: inout CamberServiceRig) {
    rig.set(.fanSpeed, to: 2150.0)
  }

  private static func substantiateFanSpeed(_ evidence: CamberServiceEvidence) -> Int {
    evidence.points("fanTach", direction: .below, weight: 2)
      + evidence.points("idleSoak", direction: .above, weight: 1)
  }

  private static func procedureHotOutlet() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "hotOutlet", name: "Loaded outlet temperature",
      operation: "Drive the thermal roller through a simulated three-minute climb.", unit: "°C",
      limits: 84.0...94.0, decimals: 1, minutes: 4, read: measureHotOutlet)
  }

  private static func measureHotOutlet(_ rig: CamberServiceRig) -> Double {
    let reference = 89.0 + rig.thermalLoad * 0.8
    return reference
      + 19.0 * rig.departure(.radiatorArea)
      + 15.0 * rig.departure(.thermostatTravel)
      + 11.0 * rig.departure(.pumpFlow)
  }

  private static func procedureValveLift() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "valveLift", name: "Thermostat lift",
      operation: "Heat the thermostat bath and read its plunger at the fixture mark.", unit: "mm",
      limits: 8.0...10.0, decimals: 1, minutes: 3, read: measureValveLift)
  }

  private static func measureValveLift(_ rig: CamberServiceRig) -> Double {
    let reference = 9.0 + rig.referenceBias * 0.16
    return reference
      - 5.0 * rig.departure(.thermostatTravel)
  }

  private static func procedureJacketFlow() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "jacketFlow", name: "Jacket circulation",
      operation: "Record the flow meter with the pump held at working speed.", unit: "L/min",
      limits: 64.0...78.0, decimals: 1, minutes: 5, read: measureJacketFlow)
  }

  private static func measureJacketFlow(_ rig: CamberServiceRig) -> Double {
    let reference = 71.0 + rig.axleLoad * 1.12
    return reference
      - 10.0 * rig.departure(.thermostatTravel)
      - 34.0 * rig.departure(.pumpFlow)
  }

  private static func procedureCapRelease() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "capRelease", name: "Cap release pressure",
      operation: "Increase reservoir pressure until the cap vents on the sealed fixture.",
      unit: "kPa",
      limits: 108.0...128.0, decimals: 0, minutes: 4, read: measureCapRelease)
  }

  private static func measureCapRelease(_ rig: CamberServiceRig) -> Double {
    let reference = 118.0 + rig.thermalLoad * 1.6
    return reference
      - 43.0 * rig.departure(.capPressure)
  }

  private static func procedureFanTach() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "fanTach", name: "Fan tachometer",
      operation: "Command full fan and count motor pulses over the sample window.", unit: "rpm",
      limits: 1950.0...2350.0, decimals: 0, minutes: 3, read: measureFanTach)
  }

  private static func measureFanTach(_ rig: CamberServiceRig) -> Double {
    let reference = 2150.0 + rig.referenceBias * 32.0
    return reference
      - 890.0 * rig.departure(.fanSpeed)
  }

  private static func procedureIdleSoak() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "idleSoak", name: "Idle heat soak",
      operation: "Log the outlet sensor during the simulated paddock stop.", unit: "°C",
      limits: 86.0...98.0, decimals: 1, minutes: 6, read: measureIdleSoak)
  }

  private static func measureIdleSoak(_ rig: CamberServiceRig) -> Double {
    let reference = 92.0 + rig.axleLoad * 0.96
    return reference
      + 8.0 * rig.departure(.radiatorArea)
      + 8.0 * rig.departure(.thermostatTravel)
      + 10.0 * rig.departure(.pumpFlow)
      + 9.0 * rig.departure(.capPressure)
      + 21.0 * rig.departure(.fanSpeed)
  }

  private static func procedureCoreSpread() -> CamberServiceProbe {
    CamberServiceProbe(
      id: "coreSpread", name: "Core temperature spread",
      operation: "Compare the hottest and coolest tubes on the loaded thermal image.", unit: "°C",
      limits: 3.0...9.0, decimals: 1, minutes: 5, read: measureCoreSpread)
  }

  private static func measureCoreSpread(_ rig: CamberServiceRig) -> Double {
    let reference = 6.0 + rig.thermalLoad * 0.48
    return reference
      + 15.0 * rig.departure(.radiatorArea)
      + 5.0 * rig.departure(.pumpFlow)
  }

}

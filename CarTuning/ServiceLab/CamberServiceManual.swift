import Foundation

nonisolated enum CamberServiceSystem: String, CaseIterable, Codable, Hashable {
  case cooling, charging, fuel, spark, intake, geometry, brakes, ride
}

nonisolated enum CamberServiceChannel: String, Codable {
  case radiatorArea, thermostatTravel, pumpFlow, capPressure, fanSpeed
  case batteryCapacity, regulatorSetpoint, earthResistance, beltTraction, rectifierRipple
  case pumpHead, filterDrop, regulatorReturn, injectorBalance, checkSeal
  case coilEnergy, plugGap, bootInsulation, crankJitter, dwellTime
  case chargeSeal, airRestriction, wastegateTravel, meterBias, throttleTravel
  case frontToe, camberSplit, casterTrail, thrustAngle, runout
  case discThickness, sliderTravel, fluidCompliance, padFriction, brakeReturn
  case reboundForce, springHeight, bushFlex, bumpClearance, linkSlack

  var calibration: (nominal: Double, worn: Double) {
    switch self {
    case .radiatorArea: (0.94, 0.48)
    case .thermostatTravel: (9.0, 4.2)
    case .pumpFlow: (71.0, 39.0)
    case .capPressure: (118.0, 76.0)
    case .fanSpeed: (2150.0, 1250.0)
    case .batteryCapacity: (62.0, 26.0)
    case .regulatorSetpoint: (14.2, 15.7)
    case .earthResistance: (0.003, 0.029)
    case .beltTraction: (0.97, 0.62)
    case .rectifierRipple: (0.05, 0.41)
    case .pumpHead: (4.8, 2.9)
    case .filterDrop: (0.16, 1.12)
    case .regulatorReturn: (3.4, 4.7)
    case .injectorBalance: (1.0, 0.68)
    case .checkSeal: (0.96, 0.53)
    case .coilEnergy: (58.0, 29.0)
    case .plugGap: (0.85, 1.38)
    case .bootInsulation: (0.97, 0.56)
    case .crankJitter: (0.35, 3.1)
    case .dwellTime: (3.1, 1.8)
    case .chargeSeal: (0.98, 0.66)
    case .airRestriction: (1.2, 5.9)
    case .wastegateTravel: (9.5, 4.1)
    case .meterBias: (1.0, 1.19)
    case .throttleTravel: (88.0, 66.0)
    case .frontToe: (0.06, -0.46)
    case .camberSplit: (0.12, 1.46)
    case .casterTrail: (0.18, 1.75)
    case .thrustAngle: (0.02, 0.48)
    case .runout: (0.34, 2.15)
    case .discThickness: (0.008, 0.045)
    case .sliderTravel: (8.2, 3.4)
    case .fluidCompliance: (0.21, 0.72)
    case .padFriction: (0.42, 0.24)
    case .brakeReturn: (0.22, 1.68)
    case .reboundForce: (1580.0, 840.0)
    case .springHeight: (147.0, 126.0)
    case .bushFlex: (1.1, 4.8)
    case .bumpClearance: (43.0, 22.0)
    case .linkSlack: (0.35, 2.7)
    }
  }
}

nonisolated enum CamberServiceManual {
  static let stations = [
    CamberCoolingBench.station,
    CamberChargingBench.station,
    CamberFuelBench.station,
    CamberSparkBench.station,
    CamberIntakeBench.station,
    CamberGeometryBench.station,
    CamberBrakesBench.station,
    CamberRideBench.station,
  ]
  static let faults = Dictionary(
    uniqueKeysWithValues: stations.flatMap(\.faults).map { ($0.id, $0) })
  static let probes = Dictionary(
    uniqueKeysWithValues: stations.flatMap(\.probes).map { ($0.id, $0) })
  static func station(_ id: CamberServiceSystem) -> CamberServiceStation {
    stations.first { $0.id == id }!
  }
}

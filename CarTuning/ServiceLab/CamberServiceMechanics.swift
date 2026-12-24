import Foundation

nonisolated struct CamberServiceStation: Identifiable {
  let id: CamberServiceSystem
  let name: String
  let symbol: String
  let brief: String
  let faults: [CamberServiceFault]
  let probes: [CamberServiceProbe]

  func ticket(_ index: Int) -> CamberServiceFault {
    faults[[2, 0, 4, 1, 3][index % faults.count]]
  }

  func dispatchOrder(after certificates: [CamberServiceCertificate]) -> [Int] {
    let closed = Set(certificates.map(\.faultID))
    let openTickets = faults.indices.filter { !closed.contains(ticket($0).id) }
    return openTickets + faults.indices.filter { closed.contains(ticket($0).id) }
  }

  func locateProbe(_ id: String) -> CamberServiceProbe? {
    probes.first { $0.id == id }
  }

  func locateFault(_ id: String) -> CamberServiceFault? {
    faults.first { $0.id == id }
  }

  func evaluate(_ rig: CamberServiceRig) -> [CamberServiceReading] {
    probes.map { $0.sample(rig) }
  }
}

nonisolated struct CamberServiceFault: Identifiable {
  let id: String
  let name: String
  let complaint: String
  let repair: String
  let minutes: Int
  let primary: String
  let corroboration: String
  let introduce: (inout CamberServiceRig, Double) -> Void
  let rectify: (inout CamberServiceRig) -> Void
  let evidence: (CamberServiceEvidence) -> Int
}

nonisolated enum CamberServiceVerdict: String, Codable {
  case below = "Low"
  case above = "High"
  case normal = "In range"
}

nonisolated struct CamberServiceProbe: Identifiable {
  let id: String
  let name: String
  let operation: String
  let unit: String
  let limits: ClosedRange<Double>
  let decimals: Int
  let minutes: Int
  let read: (CamberServiceRig) -> Double

  func formatted(_ amount: Double) -> String {
    String(format: "%.*f", locale: Locale(identifier: "en_US_POSIX"), decimals, amount)
  }

  func referenceBand() -> String {
    "\(formatted(limits.lowerBound))–\(formatted(limits.upperBound)) \(unit)"
  }

  func sample(_ rig: CamberServiceRig) -> CamberServiceReading {
    let factor = pow(10, Double(decimals))
    let value = (read(rig) * factor).rounded() / factor
    let verdict: CamberServiceVerdict =
      value < limits.lowerBound ? .below : value > limits.upperBound ? .above : .normal
    return CamberServiceReading(probeID: id, value: value, verdict: verdict)
  }
}

nonisolated struct CamberServiceReading: Codable, Equatable, Identifiable {
  let probeID: String
  let value: Double
  let verdict: CamberServiceVerdict
  var id: String { probeID }

  func display(using probe: CamberServiceProbe) -> String {
    "\(probe.formatted(value)) \(probe.unit)"
  }
}

nonisolated struct CamberServiceEvidence: Codable {
  var baseline: [String: CamberServiceReading] = [:]
  var recent: [String: CamberServiceReading] = [:]

  func points(_ probeID: String, direction: CamberServiceVerdict, weight: Int) -> Int {
    baseline[probeID]?.verdict == direction ? weight : 0
  }

  mutating func record(_ sample: CamberServiceReading, preRepair: Bool) {
    recent[sample.probeID] = sample
    if preRepair { baseline[sample.probeID] = sample }
  }
}

nonisolated struct CamberServiceRig: Codable {
  let thermalLoad: Double
  let referenceBias: Double
  let axleLoad: Double
  private var settings: [String: Double] = [:]

  init(power: Int, grip: Int, handling: Int, style: Int, seed: Int) {
    thermalLoad = tanh(Double(power - 200) / 135)
    referenceBias = sin(Double(seed) * 1.71 + Double(style) * 0.035)
    axleLoad = tanh(Double(grip + handling - 118) / 49)
  }

  mutating func set(_ key: CamberServiceChannel, to value: Double) {
    settings[key.rawValue] = value
  }

  func departure(_ key: CamberServiceChannel) -> Double {
    let scale = key.calibration
    return ((settings[key.rawValue] ?? scale.nominal) - scale.nominal)
      / (scale.worn - scale.nominal)
  }
}

nonisolated struct CamberServiceCertificate: Codable, Identifiable, Equatable {
  let id: UUID
  let faultID: String
  let system: CamberServiceSystem
  let score: Int
  let minutes: Int
  let carName: String
  let points: Int
  let retries: Int
  let repairCount: Int

  var credits: Int { 240 + 5 * score }
  var reputation: Int { 1 + score / 30 }

  func awardKey() -> String {
    "service-lab.\(system.rawValue).\(faultID)"
  }

  func rating() -> String {
    switch score {
    case 90...: "Master technician"
    case 72...: "Senior technician"
    case 52...: "Qualified technician"
    default: "Service completed"
    }
  }
}

nonisolated enum CamberServiceStage: String, Codable {
  case inspection, diagnosis, verification, certified
}

nonisolated struct CamberServiceTicket: Codable, Identifiable {
  let id: UUID
  let system: CamberServiceSystem
  let faultID: String
  let carName: String
  let projectID: UUID
  let power: Int
  var rig: CamberServiceRig
  var stage: CamberServiceStage = .inspection
  var evidence = CamberServiceEvidence()
  var diagnosis: String?
  var interventions: [String] = []
  var acceptance: [CamberServiceReading] = []
  var advice: String?
  var minutes = 0
  var retries = 0
  var certificate: CamberServiceCertificate?
  var firstCertification: Bool?

  static func issue(
    station: CamberServiceStation, index: Int, projectID: UUID, carName: String, power: Int,
    grip: Int, handling: Int, style: Int
  ) -> Self {
    let fault = station.ticket(index)
    let seed = index + CamberServiceSystem.allCases.firstIndex(of: station.id)! * 7
    var rig = CamberServiceRig(
      power: power, grip: grip, handling: handling, style: style, seed: seed)
    let severity = 0.91 + 0.12 * abs(rig.referenceBias) + 0.04 * rig.thermalLoad
    fault.introduce(&rig, severity)
    return Self(
      id: UUID(), system: station.id, faultID: fault.id, carName: carName, projectID: projectID,
      power: power, rig: rig)
  }

  var station: CamberServiceStation { CamberServiceManual.station(system) }
  var fault: CamberServiceFault { CamberServiceManual.faults[faultID]! }

  mutating func inspect(_ probeID: String) {
    guard stage == .inspection, let probe = station.locateProbe(probeID) else { return }
    let measurement = probe.sample(rig)
    evidence.record(measurement, preRepair: interventions.isEmpty)
    minutes += probe.minutes
  }

  mutating func openDiagnosis() {
    guard stage == .inspection, !evidence.baseline.isEmpty else { return }
    stage = .diagnosis
  }

  mutating func returnToBench() {
    guard stage == .diagnosis else { return }
    stage = .inspection
  }

  mutating func selectCause(_ id: String) {
    guard stage == .diagnosis, station.locateFault(id) != nil else { return }
    diagnosis = id
  }

  mutating func repair(_ id: String) {
    guard stage == .diagnosis, diagnosis != nil, let operation = station.locateFault(id) else {
      return
    }
    operation.rectify(&rig)
    interventions.append(id)
    minutes += operation.minutes
    acceptance = []
    advice = nil
    stage = .verification
  }

  mutating func requestRecheck() {
    guard stage == .diagnosis, diagnosis != nil, !interventions.isEmpty else { return }
    acceptance = []
    advice = nil
    stage = .verification
  }

  mutating func verify() {
    guard stage == .verification, acceptance.isEmpty else { return }
    minutes += 5
    acceptance = station.evaluate(rig)
    let failures = acceptance.filter { $0.verdict != .normal }
    if !failures.isEmpty {
      retries += 1
      advice =
        "\(failures.count) measurements still fall outside the reference bands. Compare the failed channels with your original evidence."
    } else if diagnosis != faultID {
      retries += 1
      advice =
        "The mechanical readings are now in range. Review the original evidence and revise the recorded cause."
    } else {
      certificate = makeCertificate()
      stage = .certified
    }
  }

  mutating func reopen() {
    guard stage == .verification, !acceptance.isEmpty else { return }
    advice = nil
    stage = .inspection
  }

  func verificationSummary() -> String {
    let passed = acceptance.filter { $0.verdict == .normal }.count
    return "\(passed) of \(station.probes.count) measurements in range"
  }

  func evidenceReview() -> String {
    let signals = [fault.primary, fault.corroboration].compactMap { station.locateProbe($0) }
    let missing = signals.filter { probe in
      guard let reading = evidence.baseline[probe.id] else { return true }
      return reading.verdict == .normal
    }
    if missing.isEmpty { return "Your original readings captured both indicators for this fault." }
    return "For stronger evidence on a future run, capture "
      + missing.map(\.name).joined(separator: " and ") + " before fitting parts."
  }

  func makeCertificate() -> CamberServiceCertificate {
    let points = fault.evidence(evidence)
    let allowance =
      fault.minutes
      + station.probes.filter { [fault.primary, fault.corroboration].contains($0.id) }.reduce(5) {
        $0 + $1.minutes
      }
    let score = max(
      15,
      73 + points * 9 - min(20, max(0, minutes - allowance) / 3) - retries * 7 - max(
        0, interventions.count - 1) * 5)
    return CamberServiceCertificate(
      id: id, faultID: faultID, system: system, score: score, minutes: minutes, carName: carName,
      points: points, retries: retries, repairCount: interventions.count)
  }

  func progressTitle() -> String {
    switch stage {
    case .inspection: "Diagnostic bench"
    case .diagnosis: "Cause & correction"
    case .verification: "Acceptance test"
    case .certified: "Service certificate"
    }
  }

  func confirmedFindings() -> [CamberServiceReading] {
    station.probes.compactMap { evidence.baseline[$0.id] }
  }
}

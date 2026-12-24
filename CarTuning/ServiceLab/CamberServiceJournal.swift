import Combine
import Foundation

struct CamberServiceArchive: Codable {
  var ticket: CamberServiceTicket?
  var records: [String: CamberServiceCertificate] = [:]
  var pending: [CamberServiceCertificate] = []

  mutating func register(_ certificate: CamberServiceCertificate) {
    let prior = records[certificate.faultID]
    if prior == nil { pending.append(certificate) }
    if certificate.score > (prior?.score ?? -1) { records[certificate.faultID] = certificate }
  }

  mutating func reconcile() {
    records = records.filter { key, item in
      CamberServiceManual.station(item.system).locateFault(key)?.id == item.faultID
    }
    pending = pending.filter { records[$0.faultID] != nil }
    if let ticket, CamberServiceManual.station(ticket.system).locateFault(ticket.faultID) == nil {
      self.ticket = nil
    }
  }
}

@MainActor
final class CamberServiceJournal: ObservableObject {
  @Published private(set) var archive: CamberServiceArchive
  private let defaults: UserDefaults
  private let storageKey = "camber.service.lab.1"

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    var restored =
      defaults.data(forKey: storageKey).flatMap {
        try? JSONDecoder().decode(CamberServiceArchive.self, from: $0)
      } ?? CamberServiceArchive()
    restored.reconcile()
    archive = restored
  }

  var ticket: CamberServiceTicket? { archive.ticket }
  var certificates: [CamberServiceCertificate] { Array(archive.records.values) }

  func best(for fault: CamberServiceFault) -> Int? {
    archive.records[fault.id]?.score
  }

  func completed(at station: CamberServiceStation) -> Int {
    station.faults.filter { archive.records[$0.id] != nil }.count
  }

  func issue(
    _ station: CamberServiceStation, index: Int, projectID: UUID, carName: String, stats: AlloyStats
  ) {
    guard archive.ticket == nil, station.faults.indices.contains(index) else { return }
    var copy = archive
    copy.ticket = .issue(
      station: station, index: index, projectID: projectID, carName: carName,
      power: stats.power, grip: stats.grip, handling: stats.handling, style: stats.style)
    save(copy)
  }

  func perform(_ edit: (inout CamberServiceTicket) -> Void) {
    var copy = archive
    guard var ticket = copy.ticket else { return }
    let wasCertified = ticket.stage == .certified
    edit(&ticket)
    if !wasCertified, let certificate = ticket.certificate {
      ticket.firstCertification = copy.records[certificate.faultID] == nil
      copy.register(certificate)
    }
    copy.ticket = ticket
    save(copy)
  }

  func returnToDispatch() {
    var copy = archive
    copy.ticket = nil
    save(copy)
  }

  func settle(_ claim: (CamberServiceCertificate) -> Void) {
    guard !archive.pending.isEmpty else { return }
    let receipts = archive.pending
    for certificate in receipts { claim(certificate) }
    var copy = archive
    copy.pending.removeAll { item in receipts.contains { $0.id == item.id } }
    save(copy)
  }

  private func save(_ state: CamberServiceArchive) {
    guard let data = try? JSONEncoder().encode(state) else { return }
    defaults.set(data, forKey: storageKey)
    archive = state
  }
}

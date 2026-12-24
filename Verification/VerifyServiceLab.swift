import Foundation

@main
struct CamberServiceVerification {
  @MainActor static func main() {
    let stations = CamberServiceManual.stations
    precondition(
      stations.count == 8 && CamberServiceManual.faults.count == 40
        && CamberServiceManual.probes.count == 56)
    let profiles = [
      AlloyStats(power: 115, grip: 40, handling: 48, style: 38),
      AlloyStats(power: 186, grip: 54, handling: 58, style: 49),
      AlloyStats(power: 700, grip: 150, handling: 136, style: 172),
    ]
    for station in stations {
      precondition(
        Set(station.faults.indices.map { station.ticket($0).id }) == Set(station.faults.map(\.id)))
      for index in station.faults.indices {
        for stats in profiles {
          verify(station, index: index, stats: stats)
        }
      }
    }
    verifyLedger(stations[0], stats: profiles[1])
    print(
      "Service lab verified: 40 fault signatures across 3 vehicle profiles, 480 incorrect repairs, correct repairs, scoring, persistence and one-time rewards."
    )
  }

  static func verify(_ station: CamberServiceStation, index: Int, stats: AlloyStats) {
    let ticket = CamberServiceTicket.issue(
      station: station, index: index, projectID: UUID(), carName: "Validation car",
      power: stats.power, grip: stats.grip, handling: stats.handling, style: stats.style)
    let fault = ticket.fault
    precondition(station.evaluate(ticket.rig).contains { $0.verdict != .normal })
    var ideal = ticket
    ideal.openDiagnosis()
    precondition(ideal.stage == .inspection)
    ideal.inspect(fault.primary)
    ideal.inspect(fault.corroboration)
    precondition(fault.evidence(ideal.evidence) == 3, "\(fault.id) lacks supporting signals")
    ideal.openDiagnosis()
    ideal.selectCause(fault.id)
    ideal.repair(fault.id)
    ideal.verify()
    precondition(ideal.stage == .certified && ideal.certificate?.score == 100)
    precondition(
      ideal.acceptance.count == 7 && ideal.acceptance.allSatisfy { $0.verdict == .normal })
    for wrong in station.faults where wrong.id != fault.id {
      var trial = ticket
      trial.inspect(fault.primary)
      trial.openDiagnosis()
      trial.selectCause(fault.id)
      trial.repair(wrong.id)
      trial.verify()
      precondition(trial.stage == .verification && trial.retries == 1 && trial.certificate == nil)
      trial.reopen()
      trial.openDiagnosis()
      trial.selectCause(wrong.id)
      trial.repair(fault.id)
      trial.verify()
      precondition(
        trial.acceptance.allSatisfy { $0.verdict == .normal } && trial.retries == 2
          && trial.certificate == nil)
      trial.reopen()
      trial.openDiagnosis()
      trial.selectCause(fault.id)
      trial.requestRecheck()
      trial.verify()
      precondition(trial.stage == .certified && trial.certificate!.score < ideal.certificate!.score)
    }
  }

  @MainActor static func verifyLedger(_ station: CamberServiceStation, stats: AlloyStats) {
    let suite = "camber.service.test.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let car = UUID()
    let journal = CamberServiceJournal(defaults: defaults)
    journal.issue(station, index: 0, projectID: car, carName: "Test", stats: stats)
    let fault = journal.ticket!.fault
    journal.perform { $0.inspect(fault.primary) }
    let restored = CamberServiceJournal(defaults: defaults)
    precondition(
      restored.ticket?.id == journal.ticket?.id && restored.ticket?.evidence.baseline.count == 1)
    restored.perform { job in
      job.openDiagnosis()
      job.selectCause(fault.id)
      job.repair(fault.id)
      job.verify()
    }
    precondition(restored.archive.pending.count == 1 && restored.ticket?.firstCertification == true)
    let garage = AlloyGarageStore(defaults: defaults)
    let before = garage.credits
    let unapplied = CamberServiceJournal(defaults: defaults)
    let award = unapplied.archive.pending.first!
    precondition(
      garage.claimWorkshopMilestone(
        award.awardKey(), title: "Test", credits: award.credits, reputation: award.reputation))
    unapplied.settle { pending in
      precondition(
        !garage.claimWorkshopMilestone(
          pending.awardKey(), title: "Test", credits: pending.credits,
          reputation: pending.reputation))
    }
    precondition(garage.credits == before + award.credits && unapplied.archive.pending.isEmpty)
    unapplied.returnToDispatch()
    unapplied.issue(station, index: 0, projectID: car, carName: "Test", stats: stats)
    unapplied.perform { job in
      job.inspect(fault.primary)
      job.inspect(fault.corroboration)
      job.openDiagnosis()
      job.selectCause(fault.id)
      job.repair(fault.id)
      job.verify()
    }
    precondition(
      unapplied.ticket?.firstCertification == false && unapplied.archive.pending.isEmpty
        && unapplied.best(for: fault) == 100)
  }
}

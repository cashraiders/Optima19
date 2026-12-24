import SwiftUI

struct CamberServiceLabScreen: View {
  @EnvironmentObject private var garage: AlloyGarageStore
  @StateObject private var journal = CamberServiceJournal()
  @State private var stationID: CamberServiceSystem = .cooling
  @State private var probeID: String?
  @State private var proposedRepair: String?
  @State private var showRepairs = false
  @State private var discard = false
  @State private var displayRecords = false

  private var station: CamberServiceStation { CamberServiceManual.station(stationID) }

  var body: some View {
    FoundryPageFrame("Technical services", journal.ticket?.progressTitle() ?? "Service lab") {
      if let ticket = journal.ticket {
        jobCard(ticket)
        switch ticket.stage {
        case .inspection: bench(ticket)
        case .diagnosis: diagnosis(ticket)
        case .verification: acceptance(ticket)
        case .certified: certificate(ticket)
        }
        if ticket.stage != .certified {
          Button("Release this ticket", role: .destructive) { discard = true }
            .font(FoundryInk.body(14, .medium)).padding(.top, 4)
        }
      } else {
        careerCard()
        stationPicker()
        ticketBoard()
      }
    }
    .id(journal.ticket?.stage.rawValue ?? "dispatch")
    .onAppear(perform: syncAwards)
    .onChange(of: journal.archive.pending.map(\.id)) { _, _ in syncAwards() }
    .confirmationDialog("Release this ticket?", isPresented: $discard) {
      Button("Release ticket", role: .destructive, action: closeTicket)
      Button("Keep working", role: .cancel) {}
    } message: {
      Text(
        "The open bench session and its measurements will be cleared. Completed certificates stay in your log."
      )
    }
    .sheet(isPresented: $displayRecords) { recordSheet() }
    .sheet(
      item: Binding(
        get: { probeID.flatMap { CamberServiceManual.probes[$0] } }, set: { probeID = $0?.id })
    ) { probe in
      probeSheet(probe)
    }
    .sheet(isPresented: $showRepairs) { repairSheet() }
  }

  private func syncAwards() {
    journal.settle { award in
      _ = garage.claimWorkshopMilestone(
        award.awardKey(),
        title: "Service lab · "
          + (CamberServiceManual.faults[award.faultID]?.name ?? "Certified repair"),
        credits: award.credits, reputation: award.reputation)
    }
  }

  private func closeTicket() {
    probeID = nil
    proposedRepair = nil
    journal.returnToDispatch()
  }

  private func careerCard() -> some View {
    FoundryBlock(inset: 0) {
      VStack(alignment: .leading, spacing: 0) {
        referenceBay()
        VStack(alignment: .leading, spacing: 12) {
          Text("Investigate a driver complaint on a simulation of your active build. Collect readings, identify the cause and prove the repair.")
            .font(FoundryInk.body(15)).foregroundStyle(FoundryInk.secondary)
          Button { displayRecords = true } label: {
            FoundryActionLabel(name: "Certificate log", symbol: "checkmark.seal", prominent: false)
          }.buttonStyle(.plain)
        }.padding(15)
      }
    }
    .clipShape(RoundedRectangle(cornerRadius: 16))
  }

  private func referenceBay() -> some View {
    ZStack(alignment: .bottomLeading) {
      GeometryReader { proxy in
        Image("BayWorkbench").resizable().scaledToFill()
          .frame(width: proxy.size.width, height: proxy.size.height).clipped()
      }
      LinearGradient(colors: [.clear, .black.opacity(0.82)], startPoint: .center, endPoint: .bottom)
      HStack(alignment: .bottom, spacing: 8) {
        VStack(alignment: .leading, spacing: 2) {
          FoundryKicker("Reference build", color: .white.opacity(0.82))
          Text(garage.activeProject.name).font(FoundryInk.title(30)).foregroundStyle(.white)
            .lineLimit(1).minimumScaleFactor(0.65)
        }
        Spacer()
        Text("\(journal.certificates.count)/\(CamberServiceManual.faults.count) certified")
          .font(FoundryInk.mono(10)).foregroundStyle(.white)
          .padding(7).background(.black.opacity(0.7), in: Capsule())
      }.padding(13)
    }
    .frame(height: 126)
  }

  private func stationPicker() -> some View {
    VStack(alignment: .leading, spacing: 8) {
      FoundryKicker("Testing station")
      Menu {
        Picker("Testing station", selection: $stationID) {
          ForEach(CamberServiceManual.stations) { bench in
            Label(bench.name, systemImage: bench.symbol).tag(bench.id)
          }
        }
      } label: {
        FoundryBlock(inset: 14) {
          HStack {
            Image(systemName: station.symbol).foregroundStyle(FoundryInk.copper)
            Text(station.name).font(FoundryInk.body(17, .semibold))
            Spacer()
            Image(systemName: "chevron.up.chevron.down").font(.caption)
          }
        }
      }
      Text(station.brief).font(FoundryInk.body(14)).foregroundStyle(FoundryInk.secondary)
    }
  }

  private func ticketBoard() -> some View {
    VStack(alignment: .leading, spacing: 10) {
      FoundrySectionHead(
        name: "Service tickets",
        detail: "\(journal.completed(at: station)) / \(station.faults.count) closed")
      ForEach(station.dispatchOrder(after: journal.certificates), id: \.self) { i in
        let fault = station.ticket(i)
        FoundryBlock {
          VStack(alignment: .leading, spacing: 9) {
            FoundryKicker("Driver report · \(station.id.rawValue.uppercased()) \(i+1)")
            Text(fault.complaint).font(FoundryInk.body(16, .medium)).fixedSize(
              horizontal: false, vertical: true)
            if let best = journal.best(for: fault) {
              FoundryFactLine(label: "Personal best", value: "\(best) / 100")
            }
            Button {
              startTicket(i)
            } label: {
              FoundryActionLabel(
                name: journal.best(for: fault) == nil ? "Open ticket" : "Practice again",
                symbol: "wrench.and.screwdriver", prominent: false)
            }.buttonStyle(.plain).accessibilityIdentifier("lab.ticket.\(station.id.rawValue).\(i)")
          }
        }
      }
    }
  }

  private func startTicket(_ index: Int) {
    let project = garage.activeProject
    journal.issue(
      station, index: index, projectID: project.id, carName: project.name,
      stats: garage.stats(for: project))
  }

  private func jobCard(_ ticket: CamberServiceTicket) -> some View {
    FoundryBlock {
      VStack(alignment: .leading, spacing: 9) {
        HStack {
          FoundryKicker(ticket.station.name)
          Spacer()
          FoundryTag(text: "\(ticket.minutes) bench min")
        }
        HStack(alignment: .firstTextBaseline) {
          Text(ticket.carName).font(FoundryInk.title(27))
          Spacer()
          FoundryKicker("\(ticket.power) hp")
        }
        Text(ticket.fault.complaint).font(FoundryInk.body(15)).foregroundStyle(FoundryInk.secondary)
      }
    }
  }

  private func bench(_ ticket: CamberServiceTicket) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      FoundrySectionHead(
        name: "Test procedures", detail: "\(ticket.evidence.baseline.count) recorded")
      ForEach(ticket.station.probes) { probe in
        Button {
          probeID = probe.id
        } label: {
          probeRow(probe, ticket: ticket)
        }.buttonStyle(.plain).accessibilityIdentifier("lab.probe.\(probe.id)")
      }
      if ticket.evidence.baseline.isEmpty {
        Text("Run a procedure to start your evidence log.").font(FoundryInk.body(14))
          .foregroundStyle(FoundryInk.secondary)
      } else {
        Button {
          journal.perform { $0.openDiagnosis() }
        } label: {
          FoundryActionLabel(name: "Record a diagnosis", symbol: "pencil.and.list.clipboard")
        }.buttonStyle(.plain)
      }
    }
  }

  private func probeRow(_ probe: CamberServiceProbe, ticket: CamberServiceTicket) -> some View {
    FoundryBlock(inset: 13) {
      HStack(spacing: 10) {
        VStack(alignment: .leading, spacing: 4) {
          Text(probe.name).font(FoundryInk.body(16, .semibold))
          Text("Reference \(probe.referenceBand())").font(FoundryInk.mono(10)).foregroundStyle(
            FoundryInk.secondary)
        }
        Spacer()
        if let result = ticket.evidence.recent[probe.id] {
          Text(result.display(using: probe)).font(FoundryInk.mono(11))
            .foregroundStyle(result.verdict == .normal ? FoundryInk.green : FoundryInk.copper)
        } else {
          FoundryKicker("\(probe.minutes) min")
        }
        Image(systemName: "chevron.right").font(.caption2)
      }
    }
  }

  private func probeSheet(_ probe: CamberServiceProbe) -> some View {
    NavigationStack {
      FoundryPageFrame("Bench procedure", probe.name) {
        FoundryBlock {
          VStack(alignment: .leading, spacing: 12) {
            Text(probe.operation).font(FoundryInk.body(17))
            FoundryFactLine(label: "Normal range", value: probe.referenceBand())
            FoundryFactLine(label: "Bench time", value: "\(probe.minutes) min")
          }
        }
        if let reading = journal.ticket?.evidence.recent[probe.id] {
          measurementCard(reading, probe)
        }
        Button {
          journal.perform { $0.inspect(probe.id) }
        } label: {
          FoundryActionLabel(
            name: journal.ticket?.evidence.recent[probe.id] == nil
              ? "Run procedure" : "Repeat measurement", symbol: "waveform.path")
        }.buttonStyle(.plain)
      }.toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { probeID = nil } } }
    }.presentationDragIndicator(.visible)
  }

  private func measurementCard(_ reading: CamberServiceReading, _ probe: CamberServiceProbe)
    -> some View
  {
    FoundryBlock {
      VStack(alignment: .leading, spacing: 10) {
        FoundryKicker("Measured value")
        Text(reading.display(using: probe)).font(FoundryInk.title(33))
        GeometryReader { geo in
          let range = probe.limits
          let span = max(range.upperBound - range.lowerBound, 0.0001)
          let scale = min(0.98, max(0.02, 0.25 + 0.5 * (reading.value - range.lowerBound) / span))
          ZStack(alignment: .leading) {
            Capsule().fill(FoundryInk.faint.opacity(0.30))
            Capsule().fill(FoundryInk.green.opacity(0.36)).frame(width: geo.size.width / 2).offset(
              x: geo.size.width / 4)
            Circle().fill(FoundryInk.ink).frame(width: 8, height: 8).offset(
              x: max(0, min(geo.size.width - 8, geo.size.width * scale - 4)))
          }
        }.frame(height: 8).accessibilityHidden(true)
        FoundryFactLine(label: "Reading", value: reading.verdict.rawValue)
      }
    }
  }

  private func diagnosis(_ ticket: CamberServiceTicket) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      baselineLog(ticket)
      FoundrySectionHead(name: "Select the cause")
      ForEach(ticket.station.faults) { candidate in
        Button {
          journal.perform { $0.selectCause(candidate.id) }
        } label: {
          selectionRow(candidate.name, checked: ticket.diagnosis == candidate.id)
        }.buttonStyle(.plain).accessibilityAddTraits(
          ticket.diagnosis == candidate.id ? .isSelected : [])
      }
      if ticket.diagnosis != nil {
        Button {
          proposedRepair = nil
          showRepairs = true
        } label: {
          FoundryActionLabel(name: "Choose a repair", symbol: "wrench.adjustable")
        }.buttonStyle(.plain)
        if !ticket.interventions.isEmpty {
          Button {
            journal.perform { $0.requestRecheck() }
          } label: {
            FoundryActionLabel(
              name: "Recheck existing work", symbol: "arrow.triangle.2.circlepath", prominent: false
            )
          }.buttonStyle(.plain)
        }
      }
      Button("Return to measurements") { journal.perform { $0.returnToBench() } }.font(
        FoundryInk.body(15, .medium))
    }
  }

  private func selectionRow(_ title: String, checked: Bool) -> some View {
    FoundryBlock(inset: 14) {
      HStack {
        Text(title).font(FoundryInk.body(15, .medium))
        Spacer()
        Image(systemName: checked ? "checkmark.circle.fill" : "circle")
          .foregroundStyle(checked ? FoundryInk.copper : FoundryInk.secondary)
      }
    }
  }

  private func baselineLog(_ ticket: CamberServiceTicket) -> some View {
    FoundryBlock {
      VStack(alignment: .leading, spacing: 10) {
        FoundryKicker("Initial evidence")
        readingList(ticket.confirmedFindings(), ticket.station)
      }
    }
  }

  private func readingList(_ readings: [CamberServiceReading], _ station: CamberServiceStation)
    -> some View
  {
    ForEach(readings) { entry in
      if let probe = station.locateProbe(entry.probeID) {
        FoundryFactLine(
          label: probe.name, value: "\(entry.display(using: probe)) · \(entry.verdict.rawValue)")
      }
    }
  }

  private func repairSheet() -> some View {
    NavigationStack {
      FoundryPageFrame("Repair order", "Service work") {
        if let ticket = journal.ticket {
          ForEach(ticket.station.faults.sorted { $0.repair < $1.repair }) { option in
            Button {
              proposedRepair = option.id
            } label: {
              selectionRow(
                "\(option.repair) · \(option.minutes) min", checked: proposedRepair == option.id)
            }.buttonStyle(.plain)
          }
          if let proposedRepair {
            Button {
              journal.perform { $0.repair(proposedRepair) }
              showRepairs = false
            } label: {
              FoundryActionLabel(name: "Perform repair", symbol: "wrench.adjustable.fill")
            }.buttonStyle(.plain)
          }
        }
      }.toolbar {
        ToolbarItem(placement: .cancellationAction) { Button("Close") { showRepairs = false } }
      }
    }.presentationDragIndicator(.visible)
  }

  private func acceptance(_ ticket: CamberServiceTicket) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      FoundryBlock {
        VStack(alignment: .leading, spacing: 10) {
          FoundryKicker("Post-repair check")
          if let repaired = ticket.interventions.last.flatMap({ ticket.station.locateFault($0) }) {
            Text(repaired.repair).font(FoundryInk.title(23))
          }
          Text(
            "The verification rig repeats all seven measurements and compares the recorded cause with the original fault."
          )
          .font(FoundryInk.body(14)).foregroundStyle(FoundryInk.secondary)
        }
      }
      if ticket.acceptance.isEmpty {
        Button {
          journal.perform { $0.verify() }
        } label: {
          FoundryActionLabel(name: "Run acceptance test", symbol: "checkmark.seal")
        }.buttonStyle(.plain)
      } else {
        if let advice = ticket.advice { Text(advice).font(FoundryInk.body(15, .semibold)) }
        FoundryBlock {
          VStack(alignment: .leading, spacing: 8) { readingList(ticket.acceptance, ticket.station) }
        }
        Button {
          journal.perform { $0.reopen() }
        } label: {
          FoundryActionLabel(name: "Reopen diagnosis", symbol: "arrow.counterclockwise")
        }.buttonStyle(.plain)
      }
    }
  }

  @ViewBuilder private func certificate(_ ticket: CamberServiceTicket) -> some View {
    if let certificate = ticket.certificate {
      FoundryBlock {
        VStack(alignment: .leading, spacing: 12) {
          FoundryIconTile(symbol: "checkmark.seal.fill", dark: true)
          Text(certificate.rating()).font(FoundryInk.title(28))
          FoundryFactLine(label: "Confirmed cause", value: ticket.fault.name)
          FoundryFactLine(label: "Score", value: "\(certificate.score) / 100")
          FoundryFactLine(label: "Evidence points", value: "\(certificate.points) / 3")
          FoundryFactLine(label: "Repairs performed", value: "\(certificate.repairCount)")
          FoundryFactLine(label: "Verification retries", value: "\(certificate.retries)")
          if let first = journal.archive.records[ticket.faultID] {
            FoundryFactLine(label: "Career best", value: "\(first.score) / 100")
          }
          if ticket.firstCertification == true {
            FoundryFactLine(
              label: "Workshop award",
              value: "\(FoundryInk.money(certificate.credits)) · +\(certificate.reputation) REP")
          }
          Text(ticket.evidenceReview())
            .font(FoundryInk.body(13)).foregroundStyle(FoundryInk.secondary)
        }
      }
      FoundryBlock {
        VStack(alignment: .leading, spacing: 8) {
          FoundryKicker(ticket.verificationSummary())
          readingList(ticket.acceptance, ticket.station)
        }
      }
      Button(action: closeTicket) {
        FoundryActionLabel(name: "Return to dispatch", symbol: "arrow.turn.down.left")
      }.buttonStyle(.plain)
    }
  }

  private func recordSheet() -> some View {
    NavigationStack {
      FoundryPageFrame("Technician career", "Certificate log") {
        if journal.certificates.isEmpty {
          Text("Complete a service ticket to earn your first certificate.").font(
            FoundryInk.body(16))
        }
        ForEach(
          journal.certificates.sorted {
            $0.score == $1.score ? $0.faultID < $1.faultID : $0.score > $1.score
          }
        ) { item in
          FoundryBlock {
            VStack(alignment: .leading, spacing: 7) {
              FoundryKicker(CamberServiceManual.station(item.system).name)
              Text(CamberServiceManual.faults[item.faultID]?.name ?? "Service ticket").font(
                FoundryInk.title(23))
              FoundryFactLine(label: item.carName, value: "\(item.score) / 100")
            }
          }
        }
      }.toolbar {
        ToolbarItem(placement: .cancellationAction) { Button("Done") { displayRecords = false } }
      }
    }
  }
}

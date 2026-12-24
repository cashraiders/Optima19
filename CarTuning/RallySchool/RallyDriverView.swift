import SwiftUI

struct CamberRallyDriverScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var session: CamberRallySession
    @State private var setting = 0.5
    @State private var armedAt: Date?
    @State private var heldTime = 0.0
    @State private var lastSplit: CamberRallySplit?
    @State private var final: CamberRallyResult?
    @State private var baseline = CamberRallyBaseline(fastest: nil, previous: nil)
    @State private var leaving = false
    let complete: (CamberRallyResult) -> CamberRallyBaseline

    init(session: CamberRallySession, complete: @escaping (CamberRallyResult) -> CamberRallyBaseline) {
        _session = State(initialValue: session)
        self.complete = complete
    }

    var body: some View {
        NavigationStack {
            Group {
                if let final {
                    CamberRallyReportScreen(result: final, baseline: baseline)
                } else if let lastSplit {
                    splitFeedback(lastSplit)
                } else if let gate = session.currentGate() {
                    practicePage(gate, state: session.currentState())
                }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { leaveButton() } }
        }
        .onChange(of: scenePhase) { _, value in if value != .active { pause() } }
        .interactiveDismissDisabled(final == nil)
        .confirmationDialog("Leave this stage?", isPresented: $leaving) {
            Button("Leave stage", role: .destructive) { dismiss() }
            Button("Keep driving", role: .cancel) {}
        } message: { Text("Completed stages stay in your log. This attempt is still in progress.") }
    }

    private func leaveButton() -> some View {
        Button(final == nil ? "Leave" : "Finish") {
            if final != nil { dismiss() } else { pause(); leaving = true }
        }
    }

    private func practicePage(_ gate: any CamberRallyGate, state: CamberRallyGateState) -> some View {
        FoundryPageFrame(session.progressTitle(), gate.title) {
            courseHeader()
            briefing(gate, state: state)
            setupControls(gate, state: state)
            timingInstrument(gate, state: state)
            primaryAction(state: state)
        }
        .id(gate.id + String(session.splits.count))
    }

    private func courseHeader() -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(session.conditions.surface.rawValue, systemImage: session.conditions.surface.symbol())
                Spacer()
                Label(session.conditions.sky.rawValue, systemImage: session.conditions.sky.symbol())
            }.font(FoundryInk.mono(11))
            ProgressView(value: session.completion()).tint(FoundryInk.copper)
        }
    }

    private func briefing(_ gate: any CamberRallyGate, state: CamberRallyGateState) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 11) {
                FoundryKicker("Co-driver note")
                Text(gate.cue).font(FoundryInk.body(17, .medium))
                Divider()
                HStack {
                    FoundryMetric(title: "Entry", value: "\(Int(state.entrySpeed.rounded())) km/h")
                    FoundryMetric(title: "Tire heat", value: CamberRallyMath.percentLabel(state.heat))
                }
            }
        }
    }

    private func setupControls(_ gate: any CamberRallyGate, state: CamberRallyGateState) -> some View {
        let limits = gate.recommendedRange(state)
        let labels = gate.input.scaleLabels()
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label(gate.input.rawValue, systemImage: gate.input.symbol()).font(FoundryInk.title(23))
                    Spacer()
                    Text(CamberRallyMath.percentLabel(setting)).font(FoundryInk.mono(15))
                }
                Slider(value: $setting, in: 0...1, step: 0.01)
                    .tint(FoundryInk.copper)
                    .accessibilityLabel(gate.input.rawValue)
                    .accessibilityValue(CamberRallyMath.percentLabel(setting))
                HStack { Text(labels.0); Spacer(); Text(labels.1) }.font(FoundryInk.mono(10))
                Text("Suggested input  \(limits.lowerBound)–\(limits.upperBound)%")
                    .font(FoundryInk.body(13, .semibold)).foregroundStyle(FoundryInk.copper)
            }
        }
    }

    private func timingInstrument(_ gate: any CamberRallyGate, state: CamberRallyGateState) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: armedAt == nil)) { tick in
            let progress = state.marker(elapsed: elapsed(at: tick.date))
            let band = gate.timingBand(state)
            VStack(alignment: .leading, spacing: 12) {
                HStack { FoundryKicker("Timing strip", color: .white.opacity(0.75)); Spacer(); timingReadout(progress) }
                strip(band: band, progress: progress)
                Text("Commit while the marker crosses the amber band. The first two full cycles are penalty-free.")
                    .font(FoundryInk.body(13)).foregroundStyle(.white.opacity(0.82))
            }
            .padding(16).background(FoundryInk.dark, in: RoundedRectangle(cornerRadius: 16))
            .onChange(of: band.contains(progress)) { _, inBand in
                if inBand && armedAt != nil { CamberFeedback.tick() }
            }
        }
    }

    private func timingReadout(_ progress: Double) -> some View {
        Text(CamberRallyMath.percentLabel(progress)).font(FoundryInk.mono(12)).foregroundStyle(.white)
    }

    private func strip(band: ClosedRange<Double>, progress: Double) -> some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4).fill(.white.opacity(0.14))
                Rectangle().fill(FoundryInk.orange).frame(width: width * (band.upperBound - band.lowerBound))
                    .offset(x: width * band.lowerBound)
                HStack(spacing: 0) {
                    ForEach(0..<20) { _ in Spacer(); Rectangle().fill(.black.opacity(0.24)).frame(width: 1) }
                }
                Rectangle().fill(.white).frame(width: 4).offset(x: max(0, min(width - 4, width * progress - 2)))
            }.clipShape(RoundedRectangle(cornerRadius: 4))
        }
        .frame(height: 27)
        .accessibilityLabel("Timing marker")
        .accessibilityValue(CamberRallyMath.percentLabel(progress))
    }

    private func primaryAction(state: CamberRallyGateState) -> some View {
        VStack(spacing: 8) {
            Button {
                if armedAt == nil { arm() } else { commit(state) }
            } label: {
                FoundryActionLabel(name: armedAt == nil ? (heldTime > 0 ? "Resume timing" : "Start timing") : "Commit gate",
                                   symbol: armedAt == nil ? "play.fill" : "flag.checkered")
            }.buttonStyle(.plain)
            .accessibilityIdentifier("camber.rally.commit")
            if armedAt != nil {
                Button(action: pause) {
                    FoundryActionLabel(name: "Pause timing", symbol: "pause.fill", prominent: false)
                }.buttonStyle(.plain)
            }
        }
    }

    private func elapsed(at now: Date) -> Double {
        heldTime + max(0, armedAt.map { now.timeIntervalSince($0) } ?? 0)
    }

    private func arm() {
        guard armedAt == nil else { return }
        armedAt = Date()
        CamberFeedback.tick()
    }

    private func pause() {
        guard armedAt != nil else { return }
        heldTime = elapsed(at: Date())
        armedAt = nil
    }

    private func commit(_ state: CamberRallyGateState) {
        guard armedAt != nil else { return }
        let time = elapsed(at: Date())
        armedAt = nil
        guard let split = session.commit(setting: setting, marker: state.marker(elapsed: time), elapsed: time) else { return }
        if let result = session.finish() {
            baseline = complete(result)
            final = result
            CamberFeedback.success()
        } else {
            lastSplit = split
            CamberFeedback.tick()
        }
    }

    private func splitFeedback(_ split: CamberRallySplit) -> some View {
        FoundryPageFrame(session.lesson.name, "Gate debrief") {
            FoundryBlock {
                VStack(alignment: .leading, spacing: 13) {
                    FoundryKicker("Gate \(split.id + 1) / \(session.lesson.gates.count)")
                    Text(split.title).font(FoundryInk.title(30))
                    Text(split.note).font(FoundryInk.body(16))
                    Divider()
                    HStack {
                        FoundryMetric(title: "Score", value: "\(split.score)/100")
                        FoundryMetric(title: "Time lost", value: CamberRallyMath.seconds(split.lost))
                    }
                    FoundryFactLine(label: "Your input / ideal", value: split.setupSummary())
                    FoundryFactLine(label: "Your marker / ideal", value: split.stripSummary())
                }
            }
            Button(action: nextGate) { FoundryActionLabel(name: "Next gate", symbol: "arrow.right") }
                .buttonStyle(.plain).accessibilityIdentifier("camber.rally.next")
        }
    }

    private func nextGate() {
        setting = 0.5
        heldTime = 0
        armedAt = nil
        lastSplit = nil
    }
}

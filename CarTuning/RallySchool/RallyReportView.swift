import SwiftUI
import Charts

struct CamberRallyReportScreen: View {
    private enum CamberRallyTrace: String, CaseIterable {
        case pace = "Speed", heat = "Tire heat", score = "Precision"

        func coordinate(_ split: CamberRallySplit) -> Double {
            switch self {
            case .pace: split.exitSpeed
            case .heat: 100 * split.heat
            case .score: 100 * split.precision
            }
        }

        func unit() -> String { self == .pace ? "km/h" : "%" }

        func domain(_ result: CamberRallyResult) -> ClosedRange<Double> {
            self == .pace ? 0...Double(max(50, result.fastestExit() + 10)) : 0...100
        }
    }

    let result: CamberRallyResult
    let baseline: CamberRallyBaseline
    @State private var trace: CamberRallyTrace = .pace
    @State private var selected = 0

    var body: some View {
        FoundryPageFrame(lessonName(), "Stage debrief") {
            resultBanner()
            stageDetails()
            coachCard()
            if let prior = baseline.previous { comparisonCard(prior) }
            traceCard()
            gateReplay()
        }
    }

    private func lessonName() -> String { CamberRallySyllabus.lesson(named: result.lessonID)?.name ?? "Rally school" }

    private func resultBanner() -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    FoundryKicker("Stage grade", color: .white.opacity(0.7))
                    Text(result.medal()).font(FoundryInk.title(38))
                }
                Spacer()
                Text("\(result.score())/100").font(FoundryInk.mono(18)).foregroundStyle(FoundryInk.orange)
            }
            Divider().overlay(.white.opacity(0.4))
            HStack {
                Text(CamberRallyMath.seconds(result.elapsed())).font(FoundryInk.title(29))
                Spacer()
                Text(timeComparison()).font(FoundryInk.mono(11))
            }
            if baseline.earnedCredits > 0 {
                Text("School award   +\(FoundryInk.money(baseline.earnedCredits))   ·   +\(baseline.earnedReputation) REP")
                    .font(FoundryInk.mono(12)).foregroundStyle(FoundryInk.orange)
            }
        }.foregroundStyle(.white).padding(17).background(FoundryInk.dark, in: RoundedRectangle(cornerRadius: 16))
    }

    private func timeComparison() -> String {
        guard let best = baseline.fastest else { return "First time" }
        let delta = result.elapsed() - best
        if abs(delta) < 0.005 { return "Personal best" }
        return delta < 0 ? String(format: "%.2f s PB", delta) : String(format: "+%.2f s to PB", delta)
    }

    private func stageDetails() -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(result.conditions.venue.name).font(FoundryInk.title(26))
            Text([result.conditions.car.name, result.conditions.surface.rawValue, result.conditions.sky.rawValue].joined(separator: "  ·  "))
                .font(FoundryInk.body(14)).foregroundStyle(FoundryInk.secondary)
        }
    }

    private func coachCard() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                FoundryKicker("Coach report")
                Text(result.coachSummary()).font(FoundryInk.body(15, .medium))
                Divider()
                scoreBreakdown()
                FoundryFactLine(label: "Time lost", value: CamberRallyMath.seconds(result.lostTime()))
                FoundryFactLine(label: "Next grade", value: nextGrade())
            }
        }
    }

    private func scoreBreakdown() -> some View {
        HStack {
            FoundryMetric(title: "Setup", value: CamberRallyMath.percentLabel(result.meanPrecision()))
            FoundryMetric(title: "Timing", value: CamberRallyMath.percentLabel(result.meanTiming()))
            FoundryMetric(title: "Clean gates", value: "\(result.cleanGates())/\(result.splits.count)")
        }
    }

    private func nextGrade() -> String {
        switch result.tier() {
        case 0: "Bronze at 60"
        case 1: "Silver at 78"
        case 2: "Gold at 90"
        default: "Gold achieved"
        }
    }

    private func comparisonCard(_ previous: CamberRallyResult) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 9) {
                FoundryKicker("Previous attempt · same conditions")
                FoundryFactLine(label: "Earlier car", value: previous.conditions.car.name)
                if let delta = baseline.elapsedDelta(for: result) {
                    FoundryFactLine(label: "Stage change", value: deltaText(delta))
                }
                if let split = baseline.greatestChange(in: result), let delta = baseline.splitDelta(for: split) {
                    FoundryFactLine(label: split.title, value: deltaText(delta))
                }
            }
        }
    }

    private func deltaText(_ delta: Double) -> String {
        if abs(delta) < 0.005 { return "Even" }
        return String(format: "%.2f s %@", abs(delta), delta < 0 ? "quicker" : "slower")
    }

    private func traceCard() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 13) {
                FoundrySectionHead(name: "Telemetry", detail: trace.unit())
                traceSelector()
                traceChart()
                HStack {
                    Text("Gate 1"); Spacer()
                    Text("Gate \(result.splits.count)")
                }.font(FoundryInk.mono(10)).foregroundStyle(FoundryInk.secondary)
            }
        }
    }

    private func traceSelector() -> some View {
        Picker("Telemetry channel", selection: $trace) {
            ForEach(CamberRallyTrace.allCases, id: \.self) { Text($0.rawValue).tag($0) }
        }.pickerStyle(.segmented)
    }

    private func traceChart() -> some View {
        Chart(result.splits) { split in
            LineMark(x: .value("Gate", split.id + 1), y: .value(trace.rawValue, trace.coordinate(split)))
                .foregroundStyle(FoundryInk.copper)
            PointMark(x: .value("Gate", split.id + 1), y: .value(trace.rawValue, trace.coordinate(split)))
                .foregroundStyle(split.id == selected ? FoundryInk.ink : FoundryInk.copper)
                .symbolSize(split.id == selected ? 65 : 28)
        }
        .chartYScale(domain: trace.domain(result))
        .chartXAxis(.hidden)
        .frame(height: 126)
        .accessibilityLabel("Gate-by-gate " + trace.rawValue.lowercased())
    }

    private func gateReplay() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            FoundrySectionHead(name: "Gate replay")
            gatePicker()
            if let split = result.splits.first(where: { $0.id == selected }) { replayCard(split) }
        }
    }

    private func gatePicker() -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 7) {
                ForEach(result.splits) { item in
                    Button { selected = item.id } label: {
                        FoundryPanelChoice(name: String(item.id + 1), symbol: nil, selected: selected == item.id)
                    }.buttonStyle(.plain)
                    .accessibilityLabel("Gate \(item.id + 1), \(item.title)")
                }
            }
        }.scrollIndicators(.hidden)
    }

    private func replayCard(_ split: CamberRallySplit) -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                HStack { Text(split.title).font(FoundryInk.title(24)); Spacer(); FoundryTag(text: "\(split.score) pts") }
                Text(split.note).font(FoundryInk.body(14)).foregroundStyle(FoundryInk.secondary)
                Divider()
                replayLine(split.input.rawValue, value: split.setupSummary(), spread: split.controlDifference())
                replayLine("Timing marker", value: split.stripSummary(), spread: split.markerDifference())
                FoundryFactLine(label: "Exit velocity", value: "\(Int(split.exitSpeed.rounded())) km/h (\(signed(split.speedChange())))")
                FoundryFactLine(label: "Sector / loss", value: CamberRallyMath.seconds(split.seconds) + " / " + CamberRallyMath.seconds(split.lost))
            }
        }
    }

    private func replayLine(_ name: String, value: String, spread: Int) -> some View {
        FoundryFactLine(label: "\(name) / ideal", value: "\(value) (\(signed(spread)))")
    }

    private func signed(_ difference: Int) -> String {
        difference > 0 ? "+\(difference)" : "\(difference)"
    }
}

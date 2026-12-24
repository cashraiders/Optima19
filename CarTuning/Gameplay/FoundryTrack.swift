import SwiftUI

struct FoundryTrackScreen: View {
    @EnvironmentObject private var store: AlloyGarageStore
    @State private var circuitID: String?
    @State private var running: AlloyCircuit?

    var body: some View {
        FoundryPageFrame("Proving ground", "Test track") {
            if let circuit = selectedCircuit() {
                circuitCard(circuit)
                circuitSelector()
                vehicleCard()
                Button { running = circuit } label: {
                    FoundryActionLabel(name: "Start test run", symbol: "flag.checkered")
                }.buttonStyle(.plain)
            }
            NavigationLink { FoundryTimingBoard() } label: {
                FoundryActionLabel(name: "Timing board", symbol: "stopwatch", prominent: false)
            }.buttonStyle(.plain)
        }
        .fullScreenCover(item: $running) { circuit in
            FoundryDriveScreen(circuit: circuit, race: nil)
        }
    }

    private func selectedCircuit() -> AlloyCircuit? {
        store.circuits.first { $0.id == circuitID } ?? store.circuits.first
    }

    private func circuitCard(_ circuit: AlloyCircuit) -> some View {
        FoundryBlock(inset: 0) {
            VStack(alignment: .leading, spacing: 0) {
                FoundryCircuitPlot(circuit: circuit, progress: nil).frame(height: 190)
                VStack(alignment: .leading, spacing: 10) {
                    FoundryKicker("Circuit profile")
                    Text(circuit.name).font(FoundryInk.title(30))
                    FoundryEquipment.lowerCaption(circuit.detail)
                    HStack {
                        FoundryMetric(title: "Length", value: String(format: "%.2f km", circuit.lengthKM))
                        FoundryMetric(title: "Corners", value: String(circuit.corners))
                        if let best = store.activeProject.bestLap[circuit.id] {
                            FoundryMetric(title: "Best lap", value: FoundryInk.seconds(best))
                        }
                    }
                }.padding(16)
            }
        }.clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func circuitSelector() -> some View {
        Menu {
            ForEach(store.circuits) { option in
                Button {
                    circuitID = option.id
                } label: {
                    if selectedCircuit()?.id == option.id { Label(option.name, systemImage: "checkmark") }
                    else { Text(option.name) }
                }
            }
        } label: {
            FoundryActionLabel(name: "Change circuit", symbol: "arrow.triangle.2.circlepath", prominent: false)
        }
        .buttonStyle(.plain)
    }

    private func vehicleCard() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 10) {
                FoundryKicker("Test vehicle")
                Text(store.activeProject.name).font(FoundryInk.title(26))
                FoundryEquipment.statRow(store.stats(for: store.activeProject))
            }
        }
    }
}

struct FoundryCircuitPlot: View {
    let circuit: AlloyCircuit
    let progress: Double?

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(FoundryInk.dark))
            drawGrid(&context, size: size)
            let points = trackPoints(in: size)
            guard !points.isEmpty else { return }
            let course = coursePath(points)
            drawCourse(&context, course: course)
            drawStart(&context, points: points)
            if let progress { drawMarker(&context, points: points, progress: progress) }
        }
        .overlay(alignment: .topLeading) {
            HStack(spacing: 6) {
                Circle().fill(FoundryInk.orange).frame(width: 6, height: 6)
                FoundryKicker(progress == nil ? "Circuit layout" : "Live telemetry", color: .white.opacity(0.82))
            }.padding(13)
        }
        .accessibilityHidden(true)
    }

    private func anchors() -> [CGPoint] {
        let count = max(4, circuit.corners)
        let seed = circuit.id.utf8.reduce(17) { ($0 * 31 + Int($1)) % 65521 }
        let offset = Double(seed % 95) * .pi / 180
        let vertices = (0..<count).map { i in
            let sample = (seed * (i + 11) * (i + 5) + i * 233) % 191
            let jitter = Double(sample % 27 - 13) / 100
            let t = (Double(i) + jitter) / Double(count) * 2 * .pi + offset
            let radius = 0.70 + Double(sample) / 550
            return CGPoint(x: cos(t) * radius, y: sin(t) * radius)
        }
        let xRange = extent(vertices.map(\.x))
        let yRange = extent(vertices.map(\.y))
        return vertices.map { p in
            CGPoint(x: 0.08 + 0.84 * (p.x - xRange.lowerBound) / (xRange.upperBound - xRange.lowerBound),
                    y: 0.12 + 0.72 * (p.y - yRange.lowerBound) / (yRange.upperBound - yRange.lowerBound))
        }
    }

    private func extent(_ values: [CGFloat]) -> ClosedRange<CGFloat> {
        (values.min() ?? 0)...(values.max() ?? 1)
    }

    private func trackPoints(in size: CGSize) -> [CGPoint] {
        let raw = anchors().map { CGPoint(x: $0.x * size.width, y: 17 + $0.y * (size.height - 25)) }
        var result: [CGPoint] = []
        for i in raw.indices {
            let previous = raw[(i + raw.count - 1) % raw.count]
            let corner = raw[i]
            let next = raw[(i + 1) % raw.count]
            let start = lerp(previous, corner, 0.63)
            let end = lerp(corner, next, 0.37)
            for step in 0...10 {
                let t = Double(step) / 10
                result.append(lerp(lerp(start, corner, t), lerp(corner, end, t), t))
            }
        }
        return result
    }

    private func lerp(_ a: CGPoint, _ b: CGPoint, _ t: Double) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }

    private func coursePath(_ points: [CGPoint]) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        path.addLines(Array(points.dropFirst()))
        path.closeSubpath()
        return path
    }

    private func drawGrid(_ context: inout GraphicsContext, size: CGSize) {
        var grid = Path()
        for x in stride(from: 0, to: size.width, by: 18) { grid.move(to: CGPoint(x: x, y: 0)); grid.addLine(to: CGPoint(x: x, y: size.height)) }
        for y in stride(from: 0, to: size.height, by: 18) { grid.move(to: CGPoint(x: 0, y: y)); grid.addLine(to: CGPoint(x: size.width, y: y)) }
        context.stroke(grid, with: .color(.white.opacity(0.075)), lineWidth: 0.6)
    }

    private func drawCourse(_ context: inout GraphicsContext, course: Path) {
        context.stroke(course, with: .color(.black.opacity(0.32)), style: StrokeStyle(lineWidth: 15, lineCap: .round, lineJoin: .round))
        context.stroke(course, with: .color(.white.opacity(0.70)), style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
        context.stroke(course, with: .color(Color(white: 0.27)), style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))
        context.stroke(course, with: .color(.white.opacity(0.48)), style: StrokeStyle(lineWidth: 0.65, dash: [4, 5]))
    }

    private func drawStart(_ context: inout GraphicsContext, points: [CGPoint]) {
        guard points.count > 1 else { return }
        let position = points[0]
        let angle = atan2(points[1].y - position.y, points[1].x - position.x)
        var flag = context
        flag.translateBy(x: position.x, y: position.y)
        flag.rotate(by: .radians(angle))
        for row in 0..<4 {
            for col in 0..<2 {
                let rect = CGRect(x: CGFloat(col * 3 - 3), y: CGFloat(row * 3 - 6), width: 3, height: 3)
                flag.fill(Path(rect), with: .color((row + col).isMultiple(of: 2) ? .white : .black))
            }
        }
    }

    private func drawMarker(_ context: inout GraphicsContext, points: [CGPoint], progress: Double) {
        let offset = max(0, min(progress, 1)) * Double(points.count)
        let index = Int(offset) % points.count
        let point = lerp(points[index], points[(index + 1) % points.count], offset - floor(offset))
        context.fill(Path(ellipseIn: CGRect(x: point.x - 8, y: point.y - 8, width: 16, height: 16)), with: .color(FoundryInk.orange.opacity(0.25)))
        context.fill(Path(ellipseIn: CGRect(x: point.x - 4.5, y: point.y - 4.5, width: 9, height: 9)), with: .color(FoundryInk.orange))
        context.stroke(Path(ellipseIn: CGRect(x: point.x - 4.5, y: point.y - 4.5, width: 9, height: 9)), with: .color(.white), lineWidth: 1)
    }
}

struct FoundryDriveScreen: View {
    let circuit: AlloyCircuit
    let race: AlloyRace?
    @EnvironmentObject private var store: AlloyGarageStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var started = false
    @State private var paused = false
    @State private var shifts: [Double] = []
    @State private var gearElapsed: Double = 0
    @State private var statusText = "Ready on the start line"
    @State private var result: AlloyRun?
    @State private var receipt: FoundryReceipt?
    private let stages = 4

    var body: some View {
        NavigationStack {
            FoundryPageFrame(race == nil ? "Test session" : "Race session", circuit.name) {
                if let result {
                    FoundryResultPanel(result: result)
                    if store.activeProject.isClient, store.canDeliver {
                        Button {
                            let action = store.deliverOrder()
                            if action.success { CamberFeedback.success() }
                            receipt = FoundryReceipt(action, success: "Vehicle delivered")
                        } label: {
                            FoundryActionLabel(name: "Deliver to client", symbol: "checkmark")
                        }.buttonStyle(.plain)
                    }
                    Button { dismiss() } label: { FoundryActionLabel(name: "Return to paddock", symbol: "arrow.turn.down.left") }
                        .buttonStyle(.plain)
                } else {
                    telemetry()
                    shiftInstrument()
                    driveControls()
                }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(result == nil && started ? "Retire" : "Close") { dismiss() } } }
        }
        .foundryReceipt($receipt)
        .interactiveDismissDisabled(started && result == nil)
        .onChange(of: scenePhase) { _, phase in if phase != .active && started { paused = true } }
        .task(id: started && !paused && result == nil) {
            if started && !paused && result == nil { await driveClock() }
        }
    }

    private var gearDuration: Double { 2.9 - Double(shifts.count) * 0.15 }
    private var revs: Double { min(1, max(0, gearElapsed / gearDuration)) }
    private var progress: Double { min(1, (Double(shifts.count) + revs) / Double(stages)) }

    private func telemetry() -> some View {
        FoundryBlock(inset: 0) {
            VStack(alignment: .leading, spacing: 0) {
                FoundryCircuitPlot(circuit: circuit, progress: progress).frame(height: 177)
                HStack {
                    FoundryMetric(title: "Gear", value: started ? String(min(stages + 1, shifts.count + 1)) : "N")
                    FoundryMetric(title: "Distance", value: String(format: "%.2f km", progress * circuit.lengthKM))
                    FoundryMetric(title: "Session", value: race == nil ? "TEST" : "RACE")
                }.padding(15)
            }
        }.clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func shiftInstrument() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 13) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Shift timing").font(FoundryInk.title(27))
                    Spacer()
                    FoundryKicker("\(shifts.count) / \(stages)")
                }
                rpmStrip()
                Text(paused ? "Session paused" : statusText).font(FoundryInk.body(15, .semibold))

                FoundryEquipment.lowerCaption("Tap Shift up when the needle reaches the orange band. Four shifts complete the lap.")
                if let race { FoundryFactLine(label: "Time to beat", value: FoundryInk.seconds(race.targetTime)) }
            }
        }
    }

    private func rpmStrip() -> some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 5).fill(FoundryInk.faint.opacity(0.5))
                Rectangle().fill(FoundryInk.orange).frame(width: width * 0.16).offset(x: width * 0.70)
                HStack(spacing: 0) {
                    ForEach(0..<15) { _ in
                        Spacer()
                        Rectangle().fill(FoundryInk.ink.opacity(0.13)).frame(width: 1)
                    }
                }
                Rectangle().fill(FoundryInk.ink).frame(width: 4).position(x: max(2, min(width - 2, width * revs)), y: proxy.size.height / 2)
            }.clipShape(RoundedRectangle(cornerRadius: 5))
        }.frame(height: 24)
        .accessibilityLabel("Engine speed").accessibilityValue("\(Int(revs * 100)) percent")
    }

    private func driveControls() -> some View {
        VStack(spacing: 10) {
            Button {
                if !started { launch() }
                else if paused { paused = false }
                else { registerShift() }
            } label: {
                FoundryActionLabel(name: !started ? "Launch" : paused ? "Resume lap" : "Shift up",
                                  symbol: !started || paused ? "play.fill" : "arrow.up")
            }.buttonStyle(.plain)
            if started && !paused {
                Button { paused = true } label: { FoundryActionLabel(name: "Pause lap", symbol: "pause.fill", prominent: false) }
                    .buttonStyle(.plain)
            }
        }
    }

    private func launch() {
        started = true
        paused = false
        gearElapsed = 0
        statusText = "Accelerating in first gear"
    }

    private func registerShift(automatic: Bool = false) {
        guard started, !paused, result == nil, shifts.count < stages else { return }
        let accuracy = automatic ? 0 : max(0, 1 - abs(revs - 0.78) / 0.48)
        let feedback = shiftFeedback(automatic: automatic, accuracy: accuracy, position: revs)
        shifts.append(accuracy)
        if !automatic { CamberFeedback.tick() }
        statusText = feedback
        gearElapsed = 0
        if shifts.count == stages {
            result = store.runTrack(circuit, shifts: shifts, race: race)
        }
    }

    private func shiftFeedback(automatic: Bool, accuracy: Double, position: Double) -> String {
        if automatic { return "Rev limiter · shift missed" }
        if accuracy > 0.83 { return "Clean shift" }
        return position < 0.70 ? "Early shift" : "Late shift"
    }

    private func driveClock() async {
        let clock = ContinuousClock()
        var last = clock.now
        while !Task.isCancelled, started, !paused, result == nil {
            do { try await Task.sleep(for: .milliseconds(32)) } catch { return }
            guard !Task.isCancelled, !paused, result == nil else { return }
            let now = clock.now
            let interval = last.duration(to: now).components
            let previousPosition = revs
            gearElapsed += min(0.15, Double(interval.seconds) + Double(interval.attoseconds) / 1e18)
            last = now
            if previousPosition < 0.70, revs >= 0.70 { CamberFeedback.tick() }
            if revs >= 1 { registerShift(automatic: true) }
        }
    }
}

struct FoundryResultPanel: View {
    let result: AlloyRun

    var body: some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 14) {
                FoundryIconTile(symbol: result.won ? "flag.checkered" : "stopwatch", dark: true)
                Text(result.title).font(FoundryInk.title(34))
                FoundryEquipment.lowerCaption(result.detail)
                Divider()
                results()
            }
        }
    }

    private func results() -> some View {
        HStack(spacing: 8) {
            if result.time > 0 { FoundryMetric(title: "Lap time", value: FoundryInk.seconds(result.time)) }
            FoundryMetric(title: "Score", value: String(result.score))
            FoundryMetric(title: "Payout", value: FoundryInk.money(result.reward))
        }
    }
}

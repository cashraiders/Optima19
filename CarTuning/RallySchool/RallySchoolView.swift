import SwiftUI

struct CamberRallySchoolScreen: View {
    @EnvironmentObject private var garage: AlloyGarageStore
    @State private var notebook = CamberRallyLog.load()
    @State private var selection = CamberRallySyllabus.lessons[0].id
    @State private var surface = CamberRallySyllabus.lessons[0].surface
    @State private var sky = CamberRallySyllabus.lessons[0].sky
    @State private var courseID = ""
    @State private var drive: CamberRallySession?
    @State private var historyRun: CamberRallyResult?

    var body: some View {
        FoundryPageFrame("Proving ground", "Rally school") {
            schoolBanner()
            curriculum()
            environmentSetup()
            entrant()
            if !notebook.latest.isEmpty { history() }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            startButton().padding(.horizontal, 20).padding(.vertical, 8).background(.regularMaterial)
        }
        .onAppear { _ = syncAwards() }
        .fullScreenCover(item: $drive) { session in
            CamberRallyDriverScreen(session: session, complete: record)
        }
        .sheet(item: $historyRun) { result in
            NavigationStack {
                CamberRallyReportScreen(result: result, baseline: notebook.baseline(for: result))
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { historyRun = nil } } }
            }
        }
    }

    private func selectedLesson() -> CamberRallyLesson {
        CamberRallySyllabus.lesson(named: selection) ?? CamberRallySyllabus.lessons[0]
    }

    private func selectedCourse() -> AlloyCircuit? {
        garage.circuits.first { $0.id == courseID } ?? garage.circuits.first
    }

    private func selectedCar() -> CamberRallyMachine {
        let project = garage.activeProject
        let stats = garage.stats(for: project)
        return .init(name: project.name, chassis: garage.car(for: project).name, power: stats.power, grip: stats.grip, handling: stats.handling)
    }

    private func makeConditions() -> CamberRallyConditions? {
        guard let course = selectedCourse() else { return nil }
        return .init(surface: surface, sky: sky,
                     venue: .init(id: course.id, name: course.name, length: course.lengthKM, bends: course.corners, traction: course.traction),
                     car: selectedCar())
    }

    private func schoolBanner() -> some View {
        ZStack(alignment: .bottomLeading) {
            GeometryReader { proxy in
                Image("BayCircuit").resizable().scaledToFill().frame(width: proxy.size.width, height: proxy.size.height).clipped()
            }
            LinearGradient(colors: [.clear, .black.opacity(0.82)], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 5) {
                Text("DRIVER TRAINING").font(FoundryInk.mono(10))
                Text("\(notebook.medals()) / \(CamberRallySyllabus.lessons.count) lessons graded")
                    .font(FoundryInk.title(28))
                Text("\(notebook.totalRuns()) completed \(notebook.totalRuns() == 1 ? "stage" : "stages")").font(FoundryInk.body(13, .medium))
            }.foregroundStyle(.white).padding(16)
        }.frame(height: 158).clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func curriculum() -> some View {
        let lesson = selectedLesson()
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 13) {
                HStack {
                    FoundryKicker("Lesson")
                    Spacer()
                    if let score = notebook.bestScore(lesson.id) { FoundryTag(text: "Best \(score)/100") }
                }
                Menu {
                    ForEach(CamberRallySyllabus.lessons) { item in
                        Button { selectLesson(item) } label: {
                            Label(item.name, systemImage: item.id == selection ? "checkmark" : item.symbol)
                        }
                    }
                } label: { optionLabel(lesson.name, symbol: lesson.symbol) }
                    .accessibilityLabel("Choose lesson, \(lesson.name)")
                Text(lesson.focus).font(FoundryInk.body(15)).foregroundStyle(FoundryInk.secondary)
                FoundryFactLine(label: "Stage notes", value: "\(lesson.gates.count) gates · \(lesson.techniqueCount()) techniques")
                FoundryFactLine(label: "School record", value: "\(notebook.runs(for: lesson.id)) \(notebook.runs(for: lesson.id) == 1 ? "attempt" : "attempts")")
                DisclosureGroup("Gate sequence") {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(lesson.gates.enumerated()), id: \.offset) { index, gate in
                            FoundryFactLine(label: "\(index + 1). \(gate.title)", value: gate.input.rawValue)
                        }
                    }.padding(.top, 8)
                }.font(FoundryInk.body(14, .semibold))
            }
        }
    }

    private func selectLesson(_ item: CamberRallyLesson) {
        selection = item.id
        surface = item.surface
        sky = item.sky
        CamberFeedback.tick()
    }

    private func optionLabel(_ text: String, symbol: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol).foregroundStyle(FoundryInk.copper)
            Text(text).font(FoundryInk.title(25))
            Spacer()
            Image(systemName: "chevron.up.chevron.down").font(.caption.bold())
        }.contentShape(Rectangle()).frame(minHeight: 34)
    }

    private func environmentSetup() -> some View {
        FoundryBlock {
            VStack(alignment: .leading, spacing: 12) {
                FoundryKicker("Closed course")
                Menu {
                    ForEach(garage.circuits) { course in
                        Button(course.name) { courseID = course.id }
                    }
                } label: { optionLabel(selectedCourse()?.name ?? "Select circuit", symbol: "point.topleft.down.curvedto.point.bottomright.up") }
                coursePicker("Surface", values: CamberRallySurface.allCases, selection: $surface)
                coursePicker("Weather", values: CamberRallySky.allCases, selection: $sky)
                Text(surface.lineDetail()).font(FoundryInk.body(13)).foregroundStyle(FoundryInk.secondary)
                if let conditions = makeConditions() { conditionsTable(conditions) }
            }
        }
    }

    private func coursePicker<T: Hashable & RawRepresentable>(_ title: String, values: [T], selection: Binding<T>) -> some View where T.RawValue == String {
        HStack {
            Text(title).font(FoundryInk.body(14, .medium))
            Spacer()
            Picker(title, selection: selection) {
                ForEach(values, id: \.self) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.menu).accessibilityLabel(title)
        }
    }

    private func conditionsTable(_ conditions: CamberRallyConditions) -> some View {
        HStack {
            FoundryMetric(title: "Grip", value: CamberRallyMath.percentLabel(conditions.availableGrip()))
            FoundryMetric(title: "Visibility", value: CamberRallyMath.percentLabel(conditions.sightDistance()))
            FoundryMetric(title: "Brake load", value: CamberRallyMath.percentLabel(conditions.stoppingLoad()))
        }.padding(.top, 3)
    }

    private func entrant() -> some View {
        let car = selectedCar()
        return FoundryBlock {
            VStack(alignment: .leading, spacing: 7) {
                FoundryKicker("Training car")
                Text(car.name).font(FoundryInk.title(25))
                Text("\(car.chassis)  ·  \(car.power) hp  ·  \(car.grip) grip  ·  \(car.handling) handling")
                    .font(FoundryInk.body(13)).foregroundStyle(FoundryInk.secondary)
            }
        }
    }

    private func startButton() -> some View {
        Button(action: start) { FoundryActionLabel(name: "Drive lesson", symbol: "flag.checkered") }
            .buttonStyle(.plain).accessibilityIdentifier("camber.rally.drive")
    }

    private func start() {
        guard let conditions = makeConditions() else { return }
        drive = CamberRallySession(lesson: selectedLesson(), conditions: conditions)
    }

    private func history() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            FoundrySectionHead(name: "Stage log", detail: "\(notebook.latest.count) saved")
            ForEach(notebook.latest) { result in
                Button { historyRun = result } label: { historyRow(result) }.buttonStyle(.plain)
            }
        }
    }

    private func historyRow(_ result: CamberRallyResult) -> some View {
        FoundryBlock {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(CamberRallySyllabus.lesson(named: result.lessonID)?.name ?? "Lesson").font(FoundryInk.title(22))
                    Text(result.conditions.venue.name + " · " + result.date.formatted(date: .abbreviated, time: .shortened))
                        .font(FoundryInk.body(12)).foregroundStyle(FoundryInk.secondary)
                }
                Spacer()
                FoundryTag(text: "\(result.score()) / 100")
                Image(systemName: "chevron.right").font(.caption)
            }
        }
    }

    private func record(_ result: CamberRallyResult) -> CamberRallyBaseline {
        var previous = notebook.baseline(for: result)
        notebook.record(result)
        notebook.persist()
        let grant = syncAwards()
        previous.earnedCredits = grant.credits
        previous.earnedReputation = grant.reputation
        return previous
    }

    private func syncAwards() -> (credits: Int, reputation: Int) {
        var credits = 0
        var reputation = 0
        let medals = ["Bronze", "Silver", "Gold"]
        for lesson in CamberRallySyllabus.lessons where notebook.tier(lesson.id) > 0 {
            for level in 1...notebook.tier(lesson.id) {
                let payout = lesson.value(for: level)
                let recognition = lesson.reputation(for: level)
                if garage.claimWorkshopMilestone(lesson.awardKey(level), title: lesson.name + " · " + medals[level - 1],
                                                  credits: payout, reputation: recognition) {
                    credits += payout
                    reputation += recognition
                }
            }
        }
        return (credits, reputation)
    }
}

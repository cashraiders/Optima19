import SwiftUI
import UIKit

@MainActor
enum CamberFeedback {
    static func enabled() -> Bool {
        UserDefaults.standard.object(forKey: "camber.haptics") as? Bool ?? true
    }

    static func tick() {
        guard enabled() else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func success() {
        guard enabled() else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

enum CamberGuideChapter: Int, CaseIterable {
    case arrival, parts, track

    var heading: (String, String) {
        switch self {
        case .arrival: ("Meet your", "first build.")
        case .parts: ("Open the", "tuning bay.")
        case .track: ("Take it", "to the track.")
        }
    }

    var instruction: String {
        switch self {
        case .arrival: "Your Kestrel RS is waiting in the garage. Take on client work to fund your own collection."
        case .parts: "Swap engines, dial in the suspension, fit wheels and bodywork, then pick the final paint."
        case .track:
            "Time your shifts on a test lap. Deliver proven builds, enter races and bring your best work to exhibitions."
        }
    }

    var plate: (String, String, String) {
        switch self {
        case .arrival: ("BayKestrel", "1994 KESTREL RS", "186 HP  /  COUPE")
        case .parts: ("BayWorkbench", "PARTS WORKBENCH", "5 SYSTEMS")
        case .track: ("BayCircuit", "PROVING GROUND", "LAP TIMING")
        }
    }

    func next() -> Self? { Self(rawValue: rawValue + 1) }
    func previous() -> Self? { Self(rawValue: rawValue - 1) }
}

struct CamberWorkshopGuide: View {
    let finish: () -> Void
    @State private var chapter = CamberGuideChapter.arrival
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let compact = geo.size.height < 630
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    CamberWordmark()
                    Spacer()
                    Button("Skip", action: completeGuide)
                        .font(.system(size: 14, weight: .semibold)).padding(.horizontal, 12).frame(minHeight: 44)
                        .accessibilityLabel("Skip guide").accessibilityIdentifier("camber.guide.skip")
                }
                Rectangle().fill(CamberInk.hairline).frame(height: 1)
                ScrollView(.vertical) {
                    VStack(alignment: .leading, spacing: compact ? 11 : 17) {
                        chapterHeading(compact: compact)
                        plate(height: compact ? 163 : min(geo.size.width * 0.62, geo.size.height * 0.33))
                        Text(chapter.instruction)
                            .font(.system(size: compact ? 15 : 17)).foregroundStyle(CamberInk.dim)
                            .lineSpacing(3).fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, compact ? 15 : 25).padding(.bottom, 8)
                }
                .scrollIndicators(.hidden)
                guideControls()
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 10)
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .background(CamberInk.canvas.ignoresSafeArea())
        .foregroundStyle(CamberInk.black)
    }

    private func chapterHeading(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: compact ? 6 : 12) {
            HStack(spacing: 8) {
                Rectangle().fill(CamberInk.amber).frame(width: 21, height: 3)
                CamberLabel("Workshop guide")
                Spacer()
                CamberLabel(String(format: "%02d / 03", chapter.rawValue + 1))
            }
            let size: CGFloat = compact ? 47 : 63
            VStack(alignment: .leading, spacing: compact ? -11 : -14) {
                Text(chapter.heading.0).font(CamberType.display(size))
                Text(chapter.heading.1).font(CamberType.italic(size))
            }
            .tracking(-1.5).accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
        }
    }

    private func plate(height: CGFloat) -> some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                Image(chapter.plate.0).resizable().scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height).clipped()
            }.frame(height: height)
            HStack(spacing: 7) {
                Rectangle().fill(CamberInk.amber).frame(width: 4, height: 13)
                CamberLabel(chapter.plate.1, .white, size: 10)
                Spacer(minLength: 2)
                CamberLabel(chapter.plate.2, .white.opacity(0.7), size: 9)
            }
            .padding(.horizontal, 13).frame(minHeight: 38).background(CamberInk.graphite)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func guideControls() -> some View {
        HStack(spacing: 15) {
            if let previous = chapter.previous() {
                Button {
                    move(to: previous)
                } label: {
                    Image(systemName: "arrow.left").frame(width: 48, height: 49)
                        .modifier(CamberSurface(radius: 12))
                }.accessibilityLabel("Previous guide page")
            } else {
                HStack(spacing: 4) {
                    ForEach(CamberGuideChapter.allCases, id: \.rawValue) { item in
                        Capsule().fill(item == chapter ? CamberInk.black : .black.opacity(0.16))
                            .frame(width: item == chapter ? 23 : 5, height: 5)
                    }
                }.accessibilityHidden(true).frame(width: 48)
            }
            Button(action: advanceGuide) {
                HStack {
                    Text(chapter == .track ? "Enter workshop" : "Continue")
                        .font(.system(size: 16, weight: .bold))
                    Spacer()
                    Image(systemName: "arrow.right").font(.system(size: 17, weight: .semibold))
                }
                .padding(.horizontal, 20).frame(minHeight: 51)
                .foregroundStyle(CamberInk.black)
                .background(CamberInk.amber, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }.accessibilityIdentifier("camber.guide.next")
        }
        .buttonStyle(.plain)
        .padding(.vertical, 7)
    }

    private func move(to page: CamberGuideChapter) {
        CamberFeedback.tick()
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { chapter = page }
    }

    private func advanceGuide() {
        if let page = chapter.next() { move(to: page) } else { completeGuide() }
    }

    private func completeGuide() {
        CamberFeedback.tick()
        finish()
    }
}

struct CamberIgnition: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lit = false

    var body: some View {
        ZStack {
            CamberInk.canvas.ignoresSafeArea()
            VStack(spacing: 23) {
                CamberWordmark().scaleEffect(1.38)
                HStack(spacing: 4) {
                    ForEach(0..<6, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(i < 4 ? CamberInk.amber : CamberInk.black.opacity(0.32))
                            .frame(width: 12, height: 4)
                            .opacity(reduceMotion || lit ? 1 : 0.22)
                            .animation(
                                reduceMotion
                                    ? nil
                                    : .easeInOut(duration: 0.42).repeatForever(autoreverses: true).delay(
                                        Double(i) * 0.055), value: lit)
                    }
                }
            }
        }
        .onAppear { lit = true }
        .accessibilityElement(children: .ignore).accessibilityLabel("Opening the workshop")
    }
}

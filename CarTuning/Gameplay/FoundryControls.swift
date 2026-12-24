import SwiftUI

enum FoundryDestination: String, Hashable, Identifiable {
    case garage, contracts, tuning, track, events, workshop
    var id: String { rawValue }
}

enum FoundryInk {
    static let canvas = CamberInk.canvas
    static let paper = CamberInk.white
    static let ink = CamberInk.black
    static let secondary = CamberInk.dim
    static let faint = Color(red: 0.775, green: 0.786, blue: 0.766)
    static let orange = CamberInk.amber
    static let copper = CamberInk.copper
    static let dark = CamberInk.graphite
    static let green = Color(red: 0.166, green: 0.443, blue: 0.290)

    static func title(_ size: CGFloat) -> Font {
        CamberType.display(size)
    }

    static func body(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    static func mono(_ size: CGFloat = 10) -> Font {
        CamberType.mono(size)
    }

    static func paint(_ string: String) -> Color {
        let cleaned = string.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard cleaned.count == 6, let rgb = UInt64(cleaned, radix: 16) else { return faint }
        return Color(red: Double(rgb >> 16) / 255,
                     green: Double((rgb >> 8) & 255) / 255,
                     blue: Double(rgb & 255) / 255)
    }

    static func money(_ amount: Int) -> String {
        "$" + amount.formatted(.number.locale(Locale(identifier: "en_US")))
    }

    static func seconds(_ time: Double) -> String {
        String(format: "%.2f s", time)
    }
}

struct FoundryGameplayPage: View {
    let destination: FoundryDestination

    @ViewBuilder var body: some View {
        switch destination {
        case .garage: FoundryGarageScreen()
        case .contracts: FoundryOrderScreen()
        case .tuning: FoundryTuneScreen()
        case .track: FoundryTrackScreen()
        case .events: FoundryEventScreen()
        case .workshop: FoundryWorkshopScreen()
        }
    }
}

struct FoundryPageFrame<Content: View>: View {
    let eyebrow: String
    let title: String
    let content: Content
    init(_ eyebrow: String, _ title: String, @ViewBuilder content: () -> Content) {
        self.eyebrow = eyebrow
        self.title = title
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                heading()
                content
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 28)
            .frame(maxWidth: 620, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(FoundryInk.canvas.ignoresSafeArea())
        .foregroundStyle(FoundryInk.ink)
        .navigationBarTitleDisplayMode(.inline)
        .tint(FoundryInk.ink)
    }

    private func heading() -> some View {
        VStack(alignment: .leading, spacing: 4) {
            FoundryKicker(eyebrow)
            Text(title).font(FoundryInk.title(46)).tracking(-1.5)
                .accessibilityAddTraits(.isHeader)
        }
    }
}

struct FoundryKicker: View {
    let text: String
    let color: Color
    init(_ text: String, color: Color = FoundryInk.secondary) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased()).font(FoundryInk.mono(10))
            .tracking(1).foregroundStyle(color)
    }
}

struct FoundryBlock<Content: View>: View {
    let content: Content
    let inset: CGFloat
    init(inset: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.inset = inset
        self.content = content()
    }
    var body: some View {
        content.padding(inset).frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .background(FoundryInk.paper.opacity(0.78), in: RoundedRectangle(cornerRadius: 16))
                    .overlay { RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.85), lineWidth: 1) }
                    .shadow(color: .black.opacity(0.045), radius: 5, y: 3)
            }
    }
}

struct FoundrySectionHead: View {
    let name: String
    var detail: String = ""
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(name).font(FoundryInk.title(26)).accessibilityAddTraits(.isHeader)
            Spacer(minLength: 4)
            if !detail.isEmpty { FoundryKicker(detail) }
        }
    }
}

struct FoundryActionLabel: View {
    let name: String
    var symbol: String = "arrow.up.right"
    var prominent = true
    var body: some View {
        HStack(spacing: 10) {
            Text(name).font(FoundryInk.body(15, .semibold))
            Spacer(minLength: 8)
            Image(systemName: symbol).font(.system(size: 13, weight: .bold))
        }
        .padding(.horizontal, 15).frame(maxWidth: .infinity, minHeight: 47)
        .foregroundStyle(FoundryInk.ink)
        .background(prominent ? FoundryInk.orange : FoundryInk.paper, in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(prominent ? .clear : FoundryInk.faint.opacity(0.75), lineWidth: 1)
        }
        .contentShape(Rectangle())
    }
}

struct FoundryMetric: View {
    let title: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            FoundryKicker(title)
            Text(value).font(FoundryInk.title(23)).minimumScaleFactor(0.70).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct FoundryFactLine: View {
    let label: String
    let value: String
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).font(FoundryInk.body(14)).foregroundStyle(FoundryInk.secondary)
            Spacer(minLength: 10)
            Text(value).font(FoundryInk.body(14, .semibold))
                .multilineTextAlignment(.trailing)
        }
    }
}

struct FoundryTag: View {
    let text: String
    var body: some View {
        Text(text.uppercased()).font(FoundryInk.mono(9))
            .tracking(0.6).foregroundStyle(FoundryInk.ink)
            .padding(.horizontal, 8).padding(.vertical, 5)
            .background(FoundryInk.orange.opacity(0.28), in: Capsule())
    }
}

struct FoundryPanelChoice: View {
    let name: String
    var symbol: String? = nil
    let selected: Bool
    var body: some View {
        HStack(spacing: 6) {
            if let symbol { Image(systemName: symbol).font(.system(size: 12, weight: .semibold)) }
            Text(name).font(FoundryInk.body(13, .semibold))
        }
        .foregroundStyle(selected ? .white : FoundryInk.secondary)
        .padding(.horizontal, 13).frame(minHeight: 38)
        .background(selected ? FoundryInk.ink : FoundryInk.paper, in: Capsule())
        .overlay { Capsule().stroke(selected ? .clear : FoundryInk.faint.opacity(0.65)) }
    }
}

struct FoundryIconTile: View {
    let symbol: String
    var dark = false
    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .medium))
            .frame(width: 40, height: 40)
            .foregroundStyle(dark ? FoundryInk.orange : FoundryInk.ink)
            .background(dark ? FoundryInk.dark : FoundryInk.canvas, in: RoundedRectangle(cornerRadius: 11))
    }
}

struct FoundryReceipt: Identifiable {
    let id = UUID()
    let title: String
    let body: String
    init(_ result: AlloyAction, success: String) {
        self.title = result.success ? success : "Workshop notice"
        self.body = result.message
    }
}

extension View {
    func foundryReceipt(_ receipt: Binding<FoundryReceipt?>) -> some View {
        alert(item: receipt) { item in
            Alert(title: Text(item.title), message: Text(item.body), dismissButton: .default(Text("Done")))
        }
    }
}

enum FoundryEquipment {
    static let categories: [AlloyCategory] = [.engine, .suspension, .wheels, .body, .paint]

    static func symbol(_ category: AlloyCategory) -> String {
        switch category {
        case .engine: "engine.combustion"
        case .suspension: "slider.vertical.3"
        case .wheels: "circle.hexagongrid"
        case .body: "car.side"
        case .paint: "paintbrush.pointed"
        }
    }

    static func describe(_ stats: AlloyStats) -> [(String, Int)] {
        [("Power / hp", stats.power), ("Grip", stats.grip), ("Handling", stats.handling), ("Style", stats.style)]
    }

    static func statRow(_ stats: AlloyStats) -> some View {
        HStack(spacing: 8) {
            ForEach(describe(stats), id: \.0) { metric in
                FoundryMetric(title: metric.0, value: String(metric.1))
            }
        }
    }

    static func lowerCaption(_ text: String) -> some View {
        Text(text).font(FoundryInk.body(14)).foregroundStyle(FoundryInk.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

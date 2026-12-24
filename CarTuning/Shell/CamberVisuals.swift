import SwiftUI

enum CamberType {
    static func display(_ size: CGFloat) -> Font {
        .custom("BarlowCondensed-Bold", size: size, relativeTo: .title)
    }

    static func italic(_ size: CGFloat) -> Font {
        .custom("BarlowCondensed-ExtraBoldItalic", size: size, relativeTo: .title)
    }

    static func mono(_ size: CGFloat) -> Font {
        .custom("SpaceMono-Regular", size: size, relativeTo: .caption)
    }
}

enum CamberInk {
    static let canvas = Color(red: 0.941, green: 0.943, blue: 0.932)
    static let white = Color(red: 0.984, green: 0.985, blue: 0.973)
    static let black = Color(red: 0.095, green: 0.104, blue: 0.103)
    static let graphite = Color(red: 0.14, green: 0.148, blue: 0.146)
    static let dim = Color(red: 0.32, green: 0.335, blue: 0.32)
    static let amber = Color(red: 1.0, green: 0.682, blue: 0.106)
    static let copper = Color(red: 0.626, green: 0.287, blue: 0.025)
    static let hairline = Color.black.opacity(0.13)
}

struct CamberSpeedmark: Shape {
    func path(in rect: CGRect) -> Path {
        var mark = Path()
        let w = rect.width
        let h = rect.height
        func stroke(_ left: CGFloat, _ right: CGFloat) {
            mark.move(to: CGPoint(x: left * w, y: h))
            mark.addLine(to: CGPoint(x: (left + 0.28) * w, y: 0))
            mark.addLine(to: CGPoint(x: right * w, y: 0))
            mark.addLine(to: CGPoint(x: (right - 0.28) * w, y: h))
            mark.closeSubpath()
        }
        stroke(0, 0.46)
        stroke(0.255, 0.72)
        stroke(0.52, 1)
        return mark
    }
}

struct CamberWordmark: View {
    var light = false
    var body: some View {
        HStack(spacing: 7) {
            CamberSpeedmark().fill(CamberInk.amber).frame(width: 31, height: 17)
            Text("CAMBERWORKS").font(CamberType.italic(25)).tracking(-0.65)
                .foregroundStyle(light ? .white : CamberInk.black)
        }
        .accessibilityLabel("Camberworks")
    }
}

struct CamberLabel: View {
    let title: String
    var color: Color
    var size: CGFloat

    init(_ title: String, _ color: Color = CamberInk.dim, size: CGFloat = 10) {
        self.title = title
        self.color = color
        self.size = size
    }

    var body: some View {
        Text(title.uppercased()).font(CamberType.mono(size))
            .tracking(1).foregroundStyle(color)
    }
}

struct CamberSurface: ViewModifier {
    var radius: CGFloat
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .background(.regularMaterial, in: shape)
            .background(CamberInk.white.opacity(0.83), in: shape)
            .overlay { shape.strokeBorder(.white.opacity(0.86)) }
            .shadow(color: .black.opacity(0.046), radius: 5, y: 3)
    }
}

struct CamberCarArt: View {
    let car: AlloyCar

    var body: some View {
        GeometryReader { proxy in
            Image(Self.asset(for: car)).resizable().scaledToFill()
                .frame(width: proxy.size.width, height: proxy.size.height).clipped()
        }
        .accessibilityHidden(true)
    }

    static func asset(for car: AlloyCar) -> String {
        if car.name == "Kestrel RS" { return "BayKestrel" }
        switch car.bodyStyle {
        case "Hatchback", "Sedan", "Roadster", "Wagon", "Fastback": return "Bay" + car.bodyStyle
        default: return "BayCoupe"
        }
    }
}

struct CamberDotGrid: View {
    var dark = false
    var body: some View {
        Canvas { context, size in
            let color: Color = dark ? .white.opacity(0.17) : .black.opacity(0.13)
            for x in stride(from: 4.0, to: size.width, by: 9.0) {
                for y in stride(from: 4.0, to: size.height, by: 9.0) {
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 1.1, height: 1.1)), with: .color(color))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

struct CamberSquareAction: View {
    var systemName: String = "arrow.up.right"
    var size: CGFloat = 40
    var body: some View {
        Image(systemName: systemName).font(.system(size: size * 0.43, weight: .semibold))
            .foregroundStyle(CamberInk.black).frame(width: size, height: size)
            .background(CamberInk.amber, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .accessibilityHidden(true)
    }
}

struct CamberProjectArt: View {
    @EnvironmentObject private var garage: AlloyGarageStore
    let project: AlloyProject

    var body: some View {
        let car = garage.car(for: project)
        if hasFittedExterior() {
            FoundryElevation(
                paint: FoundryInk.paint(garage.paintHex(for: project)), bodyStyle: car.bodyStyle,
                wheelVariant: variant(.wheels), bodyVariant: variant(.body),
                suspensionVariant: variant(.suspension)
            )
            .accessibilityLabel("Current build of " + car.name)
        } else {
            CamberCarArt(car: car)
        }
    }

    private func hasFittedExterior() -> Bool {
        [.paint, .body, .suspension, .wheels].contains { project.installedID(for: $0) != nil }
    }

    private func variant(_ category: AlloyCategory) -> Int {
        guard let id = project.installedID(for: category) else { return 0 }
        return garage.parts(for: category).firstIndex { $0.id == id } ?? 0
    }
}

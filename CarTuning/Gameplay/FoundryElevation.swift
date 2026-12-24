import SwiftUI

struct FoundryElevation: View {
    let paint: Color
    let bodyStyle: String
    let wheelVariant: Int
    let bodyVariant: Int
    let suspensionVariant: Int

    private struct FoundryCabinGeometry {
        var quarter: CGFloat
        var roofStart: CGFloat
        var roofEnd: CGFloat
        var height: CGFloat
        var cowl: CGFloat
        var pillar: CGFloat
        var fourDoors: Bool
    }

    private var canopy: FoundryCabinGeometry {
        switch bodyStyle {
        case "Wagon":
            FoundryCabinGeometry(
                quarter: 35, roofStart: 51, roofEnd: 177, height: 33, cowl: 231, pillar: 150, fourDoors: true)
        case "Hatchback":
            FoundryCabinGeometry(
                quarter: 49, roofStart: 68, roofEnd: 175, height: 36, cowl: 234, pillar: 137, fourDoors: false)
        case "Sedan":
            FoundryCabinGeometry(
                quarter: 79, roofStart: 110, roofEnd: 179, height: 38, cowl: 231, pillar: 151, fourDoors: true)
        case "Fastback":
            FoundryCabinGeometry(
                quarter: 41, roofStart: 128, roofEnd: 179, height: 40, cowl: 234, pillar: 142, fourDoors: false)
        case "Roadster":
            FoundryCabinGeometry(
                quarter: 121, roofStart: 145, roofEnd: 182, height: 46, cowl: 223, pillar: 122, fourDoors: false)
        default:
            FoundryCabinGeometry(
                quarter: 88, roofStart: 127, roofEnd: 175, height: 39, cowl: 231, pillar: 133, fourDoors: false)
        }
    }

    private func identifier(_ variant: Int, stock: [AlloyPart]) -> String {
        guard variant > 0, stock.indices.contains(variant - 1) else { return "" }
        return stock[variant - 1].id
    }

    private var kit: String { identifier(bodyVariant, stock: AlloyBodyStock.all) }
    private var wheels: String { identifier(wheelVariant, stock: AlloyWheelsStock.all) }

    private var drop: CGFloat {
        switch identifier(suspensionVariant, stock: AlloySuspensionStock.all) {
        case "rally-travel-kit": -8
        case "hillclimb-springs": -4
        case "lowering-springs", "circuit-coilovers", "inboard-pushrods": 5
        case "street-coilovers", "club-spec-dampers", "works-three-way", "crossweight-kit": 3
        case "sport-monotubes", "fast-road-package", "roll-center-kit", "two-way-reservoirs": 2
        default: 0
        }
    }

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(FoundryInk.dark))
            var grid = Path()
            for x in stride(from: 0, to: size.width, by: 18) {
                grid.move(to: .init(x: x, y: 0))
                grid.addLine(to: .init(x: x, y: size.height))
            }
            for y in stride(from: 0, to: size.height, by: 18) {
                grid.move(to: .init(x: 0, y: y))
                grid.addLine(to: .init(x: size.width, y: y))
            }
            context.stroke(grid, with: .color(.white.opacity(0.06)), lineWidth: 0.6)
            let scale = min(size.width / 360, size.height / 147)
            context.translateBy(x: (size.width - 360 * scale) / 2, y: (size.height - 147 * scale) / 2)
            context.scaleBy(x: scale, y: scale)
            context.stroke(
                line([(20, 99), (340, 99)]), with: .color(.white.opacity(0.23)),
                style: .init(lineWidth: 0.6, dash: [4, 4]))
            context.fill(
                Path(ellipseIn: CGRect(x: 38, y: 116.5, width: 283, height: 6)), with: .color(.black.opacity(0.38))
            )
            for x: CGFloat in [87, 274] {
                context.fill(
                    Path(ellipseIn: CGRect(x: x - 25, y: 73 + drop, width: 50, height: 33)),
                    with: .color(.black.opacity(0.74)))
                drawWheel(&context, x: x)
            }
            var panel = context
            panel.translateBy(x: 0, y: drop)
            drawHull(&panel)
            drawCabin(&panel)
            drawCoachlines(&panel)
            drawEquipment(&panel)
            let gauge = FoundryInk.orange.opacity(0.64)
            for points: [(CGFloat, CGFloat)] in [
                [(87, 130), (274, 130)], [(87, 126), (87, 134)], [(274, 126), (274, 134)],
            ] {
                context.stroke(line(points), with: .color(gauge), lineWidth: 0.8)
            }
        }
    }

    private func line(_ points: [(CGFloat, CGFloat)], sealed: Bool = false) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: .init(x: first.0, y: first.1))
        for point in points.dropFirst() { path.addLine(to: .init(x: point.0, y: point.1)) }
        if sealed { path.closeSubpath() }
        return path
    }

    private func drawHull(_ context: inout GraphicsContext) {
        let c = canopy
        let rear: CGFloat =
            kit == "longtail-conversion" ? 11 : kit == "tucked-bumpers" ? 33 : bodyStyle == "Hatchback" ? 37 : 26
        let nose: CGFloat = kit == "tucked-bumpers" ? 325 : 332
        var hull = Path()
        hull.move(to: .init(x: rear, y: 96))
        hull.addQuadCurve(to: .init(x: rear + 3, y: 75), control: .init(x: rear - 2, y: 81))
        hull.addQuadCurve(to: .init(x: c.quarter, y: 65), control: .init(x: rear + 10, y: 70))
        if bodyStyle == "Roadster" {
            hull.addQuadCurve(to: .init(x: 207, y: 67), control: .init(x: 163, y: 70))
            hull.addLine(to: .init(x: c.cowl, y: 64))
        } else {
            hull.addQuadCurve(
                to: .init(x: c.roofStart, y: c.height + 1), control: .init(x: c.roofStart - 10, y: c.height + 3))
            hull.addQuadCurve(
                to: .init(x: c.roofEnd, y: c.height),
                control: .init(x: (c.roofStart + c.roofEnd) / 2, y: c.height - 3))
            hull.addQuadCurve(to: .init(x: c.cowl, y: 64), control: .init(x: c.roofEnd + 12, y: c.height + 1))
        }
        hull.addQuadCurve(to: .init(x: nose - 11, y: 75), control: .init(x: 282, y: 65))
        hull.addQuadCurve(to: .init(x: nose, y: 93), control: .init(x: nose, y: 79))
        hull.addLine(to: .init(x: nose - 1, y: 98))
        hull.addLine(to: .init(x: 300, y: 103))
        for x: CGFloat in [274, 87] {
            hull.addLine(to: .init(x: x + 25, y: 99))
            hull.addQuadCurve(to: .init(x: x, y: 74), control: .init(x: x + 23, y: 74))
            hull.addQuadCurve(to: .init(x: x - 25, y: 99), control: .init(x: x - 23, y: 74))
            hull.addLine(to: .init(x: x - 25, y: 103))
            if x == 274 { hull.addLine(to: .init(x: 113, y: 103)) }
        }
        hull.addLine(to: .init(x: rear + 4, y: 100))
        hull.closeSubpath()
        context.fill(
            hull,
            with: .linearGradient(
                Gradient(stops: [
                    .init(color: paint, location: 0), .init(color: paint, location: 0.48),
                    .init(color: paint.opacity(0.74), location: 0.57),
                    .init(color: paint.opacity(0.89), location: 0.77),
                    .init(color: paint.opacity(0.62), location: 1),
                ]), startPoint: .init(x: 152, y: 38), endPoint: .init(x: 152, y: 104)))
        context.stroke(hull, with: .color(.white.opacity(0.59)), lineWidth: 1)
    }

    private func drawCabin(_ context: inout GraphicsContext) {
        let c = canopy
        if bodyStyle == "Roadster" {
            for x: CGFloat in [137, 147] {
                var seat = Path()
                seat.move(to: .init(x: x, y: 66))
                seat.addQuadCurve(to: .init(x: x - 5, y: 56), control: .init(x: x - 1, y: 60))
                seat.addQuadCurve(to: .init(x: x - 3, y: 49), control: .init(x: x - 8, y: 49))
                seat.addQuadCurve(to: .init(x: x + 3, y: 53), control: .init(x: x + 2, y: 47))
                seat.addLine(to: .init(x: x + 10, y: 66))
                seat.closeSubpath()
                context.fill(seat, with: .color(Color(white: x == 137 ? 0.18 : 0.24)))
                context.stroke(seat, with: .color(.white.opacity(0.52)), lineWidth: 0.9)
            }
            let windshield = line([(180, 45), (185, 45), (224, 64), (211, 65)], sealed: true)
            context.fill(windshield, with: .color(Color(red: 0.38, green: 0.48, blue: 0.52)))
            context.stroke(windshield, with: .color(.white.opacity(0.83)), lineWidth: 1.1)
            context.stroke(
                line([(122, 65), (146, 67), (197, 67), (209, 65)]), with: .color(.black.opacity(0.86)),
                lineWidth: 2)
            return
        }
        var glass = Path()
        glass.move(to: .init(x: c.quarter + 7, y: 64))
        glass.addQuadCurve(
            to: .init(x: c.roofStart + 2, y: c.height + 5), control: .init(x: c.roofStart - 6, y: c.height + 6))
        glass.addQuadCurve(
            to: .init(x: c.roofEnd - 1, y: c.height + 4),
            control: .init(x: (c.roofStart + c.roofEnd) / 2, y: c.height + 1))
        glass.addQuadCurve(to: .init(x: c.cowl - 9, y: 62), control: .init(x: c.roofEnd + 10, y: c.height + 5))
        glass.closeSubpath()
        context.fill(
            glass,
            with: .linearGradient(
                Gradient(colors: [
                    Color(red: 0.31, green: 0.40, blue: 0.44), Color(red: 0.11, green: 0.14, blue: 0.17),
                ]), startPoint: .init(x: 125, y: 44), endPoint: .init(x: 144, y: 67)))
        context.stroke(glass, with: .color(.white.opacity(0.66)), lineWidth: 0.85)
        context.stroke(line([(c.pillar + 5, c.height + 4), (c.pillar, 64)]), with: .color(paint), lineWidth: 3.8)
        if bodyStyle == "Wagon" {
            context.stroke(line([(99, c.height + 5), (96, 64)]), with: .color(paint), lineWidth: 3.3)
        }
    }

    private func drawCoachlines(_ context: inout GraphicsContext) {
        let c = canopy
        var door = Path()
        door.move(to: .init(x: c.pillar, y: 66))
        door.addQuadCurve(to: .init(x: c.pillar + 2, y: 94), control: .init(x: c.pillar - 3, y: 83))
        door.addLine(to: .init(x: c.cowl - 6, y: 94))
        door.addQuadCurve(to: .init(x: c.cowl - 2, y: 67), control: .init(x: c.cowl - 2, y: 78))
        context.stroke(door, with: .color(.black.opacity(0.57)), lineWidth: 0.9)
        context.stroke(
            line([(c.pillar + 5, 70), (c.pillar + 13, 70)]), with: .color(.black.opacity(0.73)), lineWidth: 1.9)
        if c.fourDoors {
            context.stroke(
                line([(c.pillar - 50, 66), (c.pillar - 49, 75), (c.pillar - 35, 94), (c.pillar + 2, 94)]),
                with: .color(.black.opacity(0.54)), lineWidth: 0.8)
            context.stroke(
                line([(c.pillar - 45, 70), (c.pillar - 38, 70)]), with: .color(.black.opacity(0.72)),
                lineWidth: 1.7)
        }
        context.stroke(line([(113, 89), (164, 91), (243, 87)]), with: .color(.white.opacity(0.25)), lineWidth: 1)
        context.fill(
            line([(302, 74), (319, 77), (324, 80), (306, 78)], sealed: true),
            with: .color(Color(red: 0.98, green: 0.83, blue: 0.54)))
        let rear: CGFloat =
            bodyStyle == "Hatchback" ? 39 : kit == "longtail-conversion" ? 13 : kit == "tucked-bumpers" ? 35 : 28
        context.fill(
            line([(rear, 78), (rear + 14, 76), (rear + 13, 80), (rear, 82)], sealed: true),
            with: .color(Color(red: 0.75, green: 0.23, blue: 0.19)))
        let intakeX: CGFloat = kit == "tucked-bumpers" ? 323 : 330
        context.fill(
            line([(intakeX - 15, 88), (intakeX - 1, 84), (intakeX, 88), (intakeX - 13, 91)], sealed: true),
            with: .color(.black.opacity(0.58)))
        context.stroke(
            line([(rear + 1, 89), (rear + 19, 91)], sealed: false), with: .color(.black.opacity(0.31)),
            lineWidth: 1.0)
        let filler = Path(roundedRect: .init(x: 110, y: 71, width: 7, height: 5), cornerRadius: 1.4)
        context.stroke(filler, with: .color(.black.opacity(0.43)), lineWidth: 0.65)
        if kit != "aero-mirrors" {
            context.fill(
                line([(c.cowl - 12, 65), (c.cowl - 17, 60), (c.cowl - 23, 59), (c.cowl - 21, 63)], sealed: true),
                with: .color(Color(white: 0.24)))
        }
    }

    private func drawEquipment(_ context: inout GraphicsContext) {
        let graphite = Color(white: 0.18)
        let alloy = Color(white: 0.77)
        func panel(_ points: [(CGFloat, CGFloat)], _ color: Color) {
            let path = line(points, sealed: true)
            context.fill(path, with: .color(color))
            context.stroke(path, with: .color(.white.opacity(0.52)), lineWidth: 0.8)
        }
        func trace(_ points: [(CGFloat, CGFloat)], _ color: Color = .white, _ width: CGFloat = 1.2) {
            context.stroke(line(points), with: .color(color), lineWidth: width)
        }
        switch kit {
        case "club-front-lip", "splitter-stays", "touring-air-dam", "sport-fascia", "endurance-nose",
            "works-silhouette":
            let deep = ["touring-air-dam", "sport-fascia", "endurance-nose", "works-silhouette"].contains(kit)
            panel(
                [(301, 102), (329, 96), (334, deep ? 99 : 96), (336, deep ? 105 : 100), (301, 106)],
                deep ? paint : graphite)
            if deep {
                panel([(311, 99), (329, 94), (331, 98), (310, 103)], graphite)
                trace([(300, 106), (337, 104)], alloy)
            }
            if kit == "splitter-stays" {
                trace([(325, 88), (331, 100)], alloy)
                trace([(314, 91), (317, 103)], alloy)
            } else if kit == "endurance-nose" {
                panel([(302, 71), (319, 74), (325, 77), (307, 76)], graphite)
            }
        case "vented-hood":
            for x: CGFloat in [249, 259, 269, 279] {
                let y = 65.5 + (x - 249) * 0.12
                panel([(x, y), (x + 8, y + 1), (x + 4, y + 3.8), (x - 4, y + 2.6)], graphite)
            }
        case "rear-spats":
            panel([(31, 93), (60, 96), (62, 104), (37, 105), (28, 100)], graphite)
        case "ducktail-lid":
            panel([(25, 74), (20, 63), (29, 65), (45, 70), (58, 70)], paint)
        case "louver-panel":
            let back: CGFloat = bodyStyle == "Roadster" ? 92 : canopy.quarter + 9
            for i in 0..<4 {
                let x = back + CGFloat(i) * 3
                let y: CGFloat = bodyStyle == "Roadster" ? 68 - CGFloat(i) * 0.6 : 62 - CGFloat(i) * 3
                trace([(x, y), (x + 16, y - 0.8)], graphite, 2.1)
            }
        case "twin-deck-wing", "swan-neck-wing":
            let high = kit == "swan-neck-wing"
            let h: CGFloat = high ? 48 : 56
            if high {
                trace([(43, 74), (49, 58), (43, 51), (33, 51)], graphite, 3.8)
                trace([(43, 74), (49, 58), (43, 51), (33, 51)], alloy, 1.1)
            } else {
                trace([(39, 74), (34, 57)], alloy, 2.2)
                panel([(20, 62), (54, 62), (58, 60), (19, 59)], graphite)
            }
            panel([(17, h - 2), (48, h), (56, h - 2), (55, h + 2), (18, h + 1)], graphite)
            panel([(17, h - 5), (22, h - 5), (22, h + 4), (17, h + 3)], graphite)
        case "rally-light-pod":
            for x: CGFloat in [308, 315] {
                let y: CGFloat = x == 308 ? 68 : 70
                let lamp = Path(ellipseIn: .init(x: x - 4, y: y - 5, width: 8, height: 9))
                context.fill(lamp, with: .color(Color(red: 1, green: 0.81, blue: 0.38)))
                context.stroke(lamp, with: .color(graphite), lineWidth: 1.6)
            }
        case "tucked-bumpers":
            trace([(30, 92), (48, 94)], graphite, 2.2)
            trace([(307, 95), (325, 91)], graphite, 2.2)
        case "canard-set":
            panel([(310, 88), (332, 80), (329, 85), (316, 90)], graphite)
            panel([(314, 92), (334, 86), (332, 90), (316, 94)], graphite)
        case "aero-mirrors":
            let x = canopy.cowl - 12
            trace([(x, 66), (x - 6, 61)], alloy)
            panel([(x - 6, 62), (x - 18, 59), (x - 12, 57), (x - 4, 59)], paint)
        case "flat-floor-tray":
            panel([(111, 102), (248, 102), (245, 106), (114, 106)], graphite)
        case "venturi-diffuser":
            panel([(24, 98), (60, 101), (62, 106), (41, 107), (22, 102)], graphite)
            for x: CGFloat in [29, 37, 45] { trace([(x, 102), (x + 5, 108)], alloy, 1.6) }
        case "carbon-deck", "longtail-conversion":
            if kit == "carbon-deck" {
                panel([(29, 74), (canopy.quarter, 64), (canopy.quarter + 2, 67), (32, 76)], graphite)
            } else {
                trace([(13, 89), (37, 87), (58, 84)], alloy, 1.2)
            }
        case "coachbuilt-shell":
            trace([(38, 74), (105, 69), (163, 73), (220, 72), (310, 75)], alloy, 1.6)
            trace([(112, 97), (182, 97), (244, 92)], alloy, 1.3)
        default: break
        }
        if ["touring-skirts", "rivetless-widebody", "coachbuilt-shell", "works-silhouette"].contains(kit) {
            panel(
                [(113, 98), (160, 99), (242, 95), (249, 102), (246, 106), (113, 105)],
                kit == "works-silhouette" ? graphite : paint)
        }
        if ["bolt-on-flares", "integrated-arches", "rivetless-widebody", "works-silhouette"].contains(kit) {
            for x: CGFloat in [87, 274] {
                var arch = Path()
                arch.move(to: .init(x: x - 29, y: 99))
                arch.addQuadCurve(to: .init(x: x, y: 71), control: .init(x: x - 26, y: 71))
                arch.addQuadCurve(to: .init(x: x + 29, y: 99), control: .init(x: x + 26, y: 71))
                let bolted = kit == "bolt-on-flares"
                context.stroke(arch, with: .color(.black.opacity(0.50)), lineWidth: 4.7)
                context.stroke(arch, with: .color(bolted ? graphite : paint), lineWidth: 3.2)
                if bolted {
                    for a in [0.20, 0.64, 1.12, 1.56, 2.04, 2.49, 2.94] {
                        context.fill(
                            Path(
                                ellipseIn: .init(
                                    x: x + 28 * cos(a) - 0.7, y: 99 - 28 * sin(a) - 0.7, width: 1.4, height: 1.4)),
                            with: .color(alloy))
                    }
                }
            }
        }
    }

    private struct FoundryRimGeometry {
        var spokes = 5
        var split = false
        var sweep: CGFloat = 0
        var diameter: CGFloat = 27
        var disc = false
        var lip = false
        var finish: Color = Color(white: 0.75)
    }

    private var rim: FoundryRimGeometry {
        var rim = FoundryRimGeometry()
        switch wheels {
        case "rally-five":
            rim.finish = Color(white: 0.92)
            rim.diameter = 25
        case "mesh-sixteen", "crosslace-alloy", "step-lip-mesh", "forged-basket":
            rim.spokes = 12
            rim.split = true
            rim.lip = wheels == "step-lip-mesh"
            rim.diameter = wheels == "mesh-sixteen" ? 25 : 28
            rim.finish = wheels == "step-lip-mesh" ? Color(red: 0.89, green: 0.72, blue: 0.46) : Color(white: 0.74)
        case "touring-disc":
            rim.disc = true
            rim.spokes = 8
            rim.diameter = 28
        case "street-split-six", "enduro-double-six":
            rim.spokes = 6
            rim.split = true
            rim.diameter = 29
        case "gravel-ring", "trail-split-rim":
            rim.spokes = 6
            rim.lip = true
            rim.diameter = 24
        case "turbine-seventeen", "aero-blade":
            rim.spokes = wheels == "aero-blade" ? 6 : 11
            rim.sweep = 0.33
            rim.diameter = 29
        case "cup-eight", "tarmac-white":
            rim.spokes = 8
            rim.finish = wheels == "tarmac-white" ? .white : Color(white: 0.66)
        case "flow-form-five", "sprint-centerlock", "concave-monoblock":
            rim.spokes = 5
            rim.diameter = 30
            rim.sweep = 0.08
        case "magnesium-ten":
            rim.spokes = 10
            rim.diameter = 30
            rim.finish = Color(red: 0.80, green: 0.70, blue: 0.56)
        case "works-forged-nine":
            rim.spokes = 9
            rim.diameter = 30
        case "carbon-barrel":
            rim.spokes = 7
            rim.diameter = 30
            rim.lip = true
            rim.finish = Color(white: 0.47)
        case "track-directional", "rainline-pro":
            rim.spokes = 7
            rim.sweep = 0.18
        case "street-semi-slick", "dry-sprint-slick", "hill-spec-soft":
            rim.spokes = 6
            rim.diameter = 29
            rim.finish = Color(white: 0.56)
        default: rim.finish = Color(white: 0.72)
        }
        return rim
    }

    private func drawWheel(_ context: inout GraphicsContext, x: CGFloat) {
        let spec = rim
        func circle(_ radius: CGFloat) -> Path {
            Path(ellipseIn: .init(x: x - radius, y: 99 - radius, width: radius * 2, height: radius * 2))
        }
        func point(_ angle: CGFloat, _ r: CGFloat) -> (CGFloat, CGFloat) {
            (x + cos(angle) * r, 99 + sin(angle) * r)
        }
        let edge = spec.diameter / 2
        context.fill(circle(21), with: .color(Color(white: 0.075)))
        context.stroke(circle(20.8), with: .color(.white.opacity(0.46)), lineWidth: 1.1)
        context.stroke(circle(18.9), with: .color(.white.opacity(0.15)), lineWidth: 0.75)
        context.fill(circle(edge), with: .color(Color(white: 0.23)))
        context.stroke(circle(edge - 2.8), with: .color(.white.opacity(0.16)), lineWidth: 2)
        if spec.disc { context.fill(circle(edge - 1), with: .color(spec.finish)) }
        for spoke in 0..<spec.spokes {
            let a = CGFloat(spoke) * 2 * .pi / CGFloat(spec.spokes) - .pi / 2
            if spec.disc {
                let pt = point(a, edge - 3.3)
                context.fill(
                    Path(ellipseIn: .init(x: pt.0 - 1.6, y: pt.1 - 1.6, width: 3.2, height: 3.2)),
                    with: .color(Color(white: 0.20)))
            } else if spec.split {
                let stem = point(a, edge * 0.52)
                context.stroke(
                    line([point(a, 2), stem, point(a + 0.16, edge - 0.7)]), with: .color(spec.finish),
                    lineWidth: 1.15)
                context.stroke(
                    line([stem, point(a - 0.16, edge - 0.7)]), with: .color(spec.finish), lineWidth: 1.05)
            } else {
                let blade = line(
                    [
                        point(a - 0.24, 2.8), point(a - 0.13 + spec.sweep, edge - 0.7),
                        point(a + 0.13 + spec.sweep, edge - 0.7), point(a + 0.24, 2.8),
                    ], sealed: true)
                context.fill(blade, with: .color(spec.finish))
            }
        }
        context.stroke(circle(edge), with: .color(.white.opacity(0.85)), lineWidth: spec.lip ? 2.4 : 1.3)
        context.fill(circle(3.2), with: .color(Color(white: 0.70)))
        context.fill(circle(1.7), with: .color(FoundryInk.orange))
    }
}

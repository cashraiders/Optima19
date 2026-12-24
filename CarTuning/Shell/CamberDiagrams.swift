import SwiftUI

struct CamberTurboPlate: View {
    private let steel = Color(red: 0.26, green: 0.255, blue: 0.216)

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width / 136, size.height / 80)
            context.translateBy(x: size.width / 2 - 68 * scale, y: size.height / 2 - 38 * scale)
            context.scaleBy(x: scale, y: scale)
            let center = CGPoint(x: 70, y: 40)
            let shade = GraphicsContext.Shading.color(steel)
            func ring(_ radius: CGFloat, _ width: CGFloat) {
                let box = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                context.stroke(Path(ellipseIn: box), with: shade, lineWidth: width)
            }
            var housing = Path()
            housing.move(to: CGPoint(x: 80, y: 11))
            housing.addQuadCurve(to: CGPoint(x: 37, y: 35), control: CGPoint(x: 44, y: 4))
            housing.addQuadCurve(to: CGPoint(x: 42, y: 57), control: CGPoint(x: 34, y: 48))
            housing.addLine(to: CGPoint(x: 32, y: 63))
            housing.addLine(to: CGPoint(x: 24, y: 52))
            housing.addLine(to: CGPoint(x: 19, y: 56))
            housing.addLine(to: CGPoint(x: 32, y: 75))
            housing.addLine(to: CGPoint(x: 38, y: 71))
            housing.addLine(to: CGPoint(x: 36, y: 68))
            housing.addLine(to: CGPoint(x: 49, y: 61))
            housing.addQuadCurve(to: CGPoint(x: 92, y: 52), control: CGPoint(x: 74, y: 81))
            housing.addQuadCurve(to: CGPoint(x: 99, y: 34), control: CGPoint(x: 99, y: 42))
            housing.addLine(to: CGPoint(x: 118, y: 34))
            housing.addLine(to: CGPoint(x: 118, y: 14))
            housing.addLine(to: CGPoint(x: 83, y: 14))
            housing.closeSubpath()
            context.fill(housing, with: .color(CamberInk.amber.opacity(0.35)))
            context.stroke(housing, with: shade, style: StrokeStyle(lineWidth: 1.55, lineJoin: .round))
            context.stroke(Path(CGRect(x: 117, y: 11, width: 5, height: 26)), with: shade, lineWidth: 1.5)
            ring(24, 1.6)
            ring(20, 1)
            ring(15.5, 1.1)
            ring(4.3, 1.4)
            for i in 0..<11 {
                var blade = Path()
                blade.move(to: CGPoint(x: 5, y: 0))
                blade.addQuadCurve(to: CGPoint(x: 14.8, y: -3.1), control: CGPoint(x: 9.5, y: -5.2))
                blade.addQuadCurve(to: CGPoint(x: 5, y: 0), control: CGPoint(x: 11, y: 0.4))
                let transform = CGAffineTransform(translationX: center.x, y: center.y).rotated(
                    by: Double(i) * 2 * .pi / 11)
                context.fill(blade.applying(transform), with: shade)
            }
            for i in 0..<6 {
                let angle = Double(i) * .pi / 3 + 0.3
                let x = center.x + 26 * cos(angle)
                let y = center.y + 26 * sin(angle)
                context.stroke(
                    Path(ellipseIn: CGRect(x: x - 1.6, y: y - 1.6, width: 3.2, height: 3.2)), with: shade,
                    lineWidth: 0.7)
            }
            var axis = Path()
            axis.move(to: CGPoint(x: 5, y: 40))
            axis.addLine(to: CGPoint(x: 134, y: 40))
            axis.move(to: CGPoint(x: 70, y: 3))
            axis.addLine(to: CGPoint(x: 70, y: 78))
            context.stroke(
                axis, with: .color(steel.opacity(0.42)), style: StrokeStyle(lineWidth: 0.5, dash: [4, 2, 1, 2]))
        }.accessibilityHidden(true)
    }
}

struct CamberTrackPlate: View {
    var body: some View {
        Canvas { context, size in
            let scale = min(size.width / 142, size.height / 78)
            context.translateBy(x: size.width / 2 - 71 * scale, y: size.height / 2 - 39 * scale)
            context.scaleBy(x: scale, y: scale)
            var path = Path()
            path.move(to: CGPoint(x: 24, y: 53))
            path.addQuadCurve(to: CGPoint(x: 57, y: 17), control: CGPoint(x: 39, y: 32))
            path.addQuadCurve(to: CGPoint(x: 70, y: 17), control: CGPoint(x: 67, y: 8))
            path.addLine(to: CGPoint(x: 73, y: 25))
            path.addQuadCurve(to: CGPoint(x: 83, y: 29), control: CGPoint(x: 75, y: 30))
            path.addLine(to: CGPoint(x: 111, y: 22))
            path.addQuadCurve(to: CGPoint(x: 123, y: 32), control: CGPoint(x: 124, y: 19))
            path.addQuadCurve(to: CGPoint(x: 111, y: 45), control: CGPoint(x: 124, y: 40))
            path.addLine(to: CGPoint(x: 88, y: 54))
            path.addQuadCurve(to: CGPoint(x: 74, y: 52), control: CGPoint(x: 80, y: 57))
            path.addQuadCurve(to: CGPoint(x: 58, y: 53), control: CGPoint(x: 65, y: 48))
            path.addLine(to: CGPoint(x: 31, y: 65))
            path.addQuadCurve(to: CGPoint(x: 24, y: 53), control: CGPoint(x: 15, y: 69))
            path.closeSubpath()
            context.stroke(
                path, with: .color(.white.opacity(0.6)),
                style: .init(lineWidth: 6.4, lineCap: .round, lineJoin: .round))
            context.stroke(
                path, with: .color(CamberInk.graphite),
                style: .init(lineWidth: 4.8, lineCap: .round, lineJoin: .round))
            context.stroke(
                path, with: .color(CamberInk.amber),
                style: .init(lineWidth: 1.15, lineCap: .round, lineJoin: .round))
            var gate = Path()
            gate.move(to: CGPoint(x: 41, y: 27))
            gate.addLine(to: CGPoint(x: 49, y: 35))
            context.stroke(gate, with: .color(.white), lineWidth: 2)
            context.fill(
                Path(ellipseIn: .init(x: 18.5, y: 54, width: 6, height: 6)), with: .color(CamberInk.amber))
        }.accessibilityHidden(true)
    }
}

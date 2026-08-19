import SwiftUI

struct SensayBrandMark: View {
    var showsBackground = false

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)

            ZStack {
                if showsBackground {
                    RoundedRectangle(cornerRadius: side * 0.22, style: .continuous)
                        .fill(SensayTheme.paper)
                }

                ZStack {
                    BookPageShape(side: .left)
                        .fill(SensayTheme.coral)
                    BookPageShape(side: .right)
                        .fill(SensayTheme.sage)

                    FeelingDrop()
                        .fill(SensayTheme.sky)
                        .frame(width: side * 0.16, height: side * 0.32)
                        .rotationEffect(.degrees(-31))
                        .offset(x: -side * 0.21, y: -side * 0.34)

                    FeelingDrop()
                        .fill(SensayTheme.honey)
                        .frame(width: side * 0.16, height: side * 0.35)
                        .offset(y: -side * 0.40)

                    FeelingDrop()
                        .fill(SensayTheme.lavender)
                        .frame(width: side * 0.16, height: side * 0.32)
                        .rotationEffect(.degrees(31))
                        .offset(x: side * 0.21, y: -side * 0.34)

                    BrandSmile()
                        .stroke(.white, style: StrokeStyle(lineWidth: max(side * 0.04, 1.2), lineCap: .round))
                        .frame(width: side * 0.44, height: side * 0.17)
                        .offset(y: side * 0.09)
                }
                .padding(side * 0.09)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

private struct BookPageShape: Shape {
    enum Side { case left, right }
    let side: Side

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let middle = rect.midX
        let top = rect.height * 0.36
        let bottom = rect.height * 0.88

        if side == .left {
            path.move(to: CGPoint(x: middle, y: top + 12))
            path.addCurve(
                to: CGPoint(x: rect.width * 0.10, y: top),
                control1: CGPoint(x: middle * 0.72, y: top - 5),
                control2: CGPoint(x: rect.width * 0.24, y: top - 2)
            )
            path.addLine(to: CGPoint(x: rect.width * 0.10, y: bottom - 12))
            path.addCurve(
                to: CGPoint(x: middle, y: bottom),
                control1: CGPoint(x: rect.width * 0.22, y: bottom - 8),
                control2: CGPoint(x: middle * 0.74, y: bottom - 2)
            )
        } else {
            path.move(to: CGPoint(x: middle, y: top + 12))
            path.addCurve(
                to: CGPoint(x: rect.width * 0.90, y: top),
                control1: CGPoint(x: middle + rect.width * 0.14, y: top - 5),
                control2: CGPoint(x: rect.width * 0.76, y: top - 2)
            )
            path.addLine(to: CGPoint(x: rect.width * 0.90, y: bottom - 12))
            path.addCurve(
                to: CGPoint(x: middle, y: bottom),
                control1: CGPoint(x: rect.width * 0.78, y: bottom - 8),
                control2: CGPoint(x: middle + rect.width * 0.13, y: bottom - 2)
            )
        }

        path.closeSubpath()
        return path
    }
}

private struct FeelingDrop: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control1: CGPoint(x: rect.minX - rect.width * 0.14, y: rect.height * 0.52),
            control2: CGPoint(x: rect.minX, y: rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.minY),
            control2: CGPoint(x: rect.maxX + rect.width * 0.14, y: rect.height * 0.52)
        )
        return path
    }
}

private struct BrandSmile: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        return path
    }
}

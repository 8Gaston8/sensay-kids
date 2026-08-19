import SwiftUI

struct StoryCharacterView: View {
    let world: StoryWorld
    var moodSymbol: String? = nil

    var body: some View {
        ZStack {
            Ellipse()
                .fill(Color.black.opacity(0.07))
                .frame(width: 142, height: 28)
                .offset(y: 84)

            characterDetails

            RoundedRectangle(cornerRadius: 48, style: .continuous)
                .fill(bodyColor)
                .frame(width: bodySize.width, height: bodySize.height)
                .overlay {
                    RoundedRectangle(cornerRadius: 48, style: .continuous)
                        .stroke(.white.opacity(0.52), lineWidth: 3)
                }
                .shadow(color: bodyColor.opacity(0.22), radius: 12, y: 8)

            face
                .offset(y: 4)

            worldDetail

            if let moodSymbol {
                Image(systemName: moodSymbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(SensayTheme.ink.opacity(0.70))
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.74))
                    .clipShape(Circle())
                    .offset(x: 72, y: -66)
            }
        }
        .frame(width: 230, height: 230)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var characterDetails: some View {
        switch world {
        case .magic:
            Image(systemName: "triangle.fill")
                .font(.system(size: 108))
                .foregroundStyle(SensayTheme.lavender.opacity(0.82))
                .offset(y: -76)
        case .woodland:
            HStack(spacing: 55) {
                Capsule().fill(bodyColor).frame(width: 38, height: 92).rotationEffect(.degrees(-10))
                Capsule().fill(bodyColor).frame(width: 38, height: 92).rotationEffect(.degrees(10))
            }
            .offset(y: -71)
        case .ocean:
            HStack(spacing: 104) {
                Image(systemName: "arrowtriangle.left.fill")
                Image(systemName: "arrowtriangle.right.fill")
            }
            .font(.system(size: 48))
            .foregroundStyle(bodyColor)
            .offset(y: 14)
        case .vehicles:
            HStack(spacing: 60) {
                Circle().fill(SensayTheme.ink.opacity(0.72)).frame(width: 42, height: 42)
                Circle().fill(SensayTheme.ink.opacity(0.72)).frame(width: 42, height: 42)
            }
            .offset(y: 68)
        case .space:
            Capsule()
                .fill(SensayTheme.lavender)
                .frame(width: 12, height: 58)
                .offset(y: -90)
            Circle()
                .fill(SensayTheme.honey)
                .frame(width: 28, height: 28)
                .offset(y: -122)
        case .neighborhood:
            HStack(spacing: 68) {
                Circle().fill(bodyColor).frame(width: 55, height: 55)
                Circle().fill(bodyColor).frame(width: 55, height: 55)
            }
            .offset(y: -65)
        }
    }

    private var face: some View {
        VStack(spacing: 16) {
            HStack(spacing: 34) {
                Circle().fill(SensayTheme.ink.opacity(0.80)).frame(width: 11, height: 14)
                Circle().fill(SensayTheme.ink.opacity(0.80)).frame(width: 11, height: 14)
            }
            SmileShape()
                .stroke(SensayTheme.ink.opacity(0.72), style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .frame(width: 42, height: 20)
        }
    }

    @ViewBuilder
    private var worldDetail: some View {
        switch world {
        case .magic:
            Image(systemName: "sparkles")
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(.white.opacity(0.90))
                .offset(x: 55, y: -68)
        case .woodland:
            Image(systemName: "leaf.fill")
                .font(.system(size: 26))
                .foregroundStyle(.white.opacity(0.70))
                .offset(x: 48, y: 48)
        case .ocean:
            Circle()
                .fill(.white.opacity(0.62))
                .frame(width: 20, height: 20)
                .offset(x: 68, y: -48)
        case .vehicles:
            Image(systemName: "bolt.fill")
                .font(.system(size: 26))
                .foregroundStyle(SensayTheme.honey)
                .offset(x: 48, y: 2)
        case .space:
            Image(systemName: "star.fill")
                .font(.system(size: 25))
                .foregroundStyle(SensayTheme.honey)
                .offset(x: 52, y: 50)
        case .neighborhood:
            Image(systemName: "heart.fill")
                .font(.system(size: 24))
                .foregroundStyle(.white.opacity(0.74))
                .offset(y: 58)
        }
    }

    private var bodyColor: Color {
        switch world {
        case .magic: SensayTheme.lavender
        case .woodland: SensayTheme.sage
        case .ocean: SensayTheme.sky
        case .vehicles: SensayTheme.coral
        case .space: Color(red: 0.64, green: 0.68, blue: 0.78)
        case .neighborhood: Color(red: 0.80, green: 0.65, blue: 0.56)
        }
    }

    private var bodySize: CGSize {
        world == .ocean ? CGSize(width: 174, height: 124) : CGSize(width: 142, height: 142)
    }
}

private struct SmileShape: Shape {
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

import SwiftUI

struct StoryIllustrationView: View {
    let world: StoryWorld
    let moodSymbol: String?
    var sceneIndex = 0

    var body: some View {
        GeometryReader { proxy in
            let shortSide = min(proxy.size.width, proxy.size.height)
            let characterScale = min(max(shortSide / 280, 0.48), 1.35)

            ZStack {
                StoryWorldEnvironmentView(world: world, sceneIndex: sceneIndex)

                StoryCharacterView(world: .neighborhood, moodSymbol: nil)
                    .scaleEffect(characterScale * 0.58)
                    .offset(
                        x: sceneIndex.isMultiple(of: 2) ? -shortSide * 0.30 : shortSide * 0.29,
                        y: shortSide * 0.17
                    )

                StoryCharacterView(world: world, moodSymbol: moodSymbol)
                    .scaleEffect(characterScale)
                    .offset(
                        x: sceneIndex.isMultiple(of: 2) ? shortSide * 0.08 : -shortSide * 0.07,
                        y: shortSide * 0.07
                    )

                StorySceneProp(symbol: moodSymbol ?? world.symbol, sceneIndex: sceneIndex)
                    .scaleEffect(min(max(shortSide / 420, 0.60), 1.1))
                    .offset(
                        x: sceneIndex.isMultiple(of: 2) ? shortSide * 0.30 : -shortSide * 0.31,
                        y: -shortSide * 0.20
                    )
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

private struct StorySceneProp: View {
    let symbol: String
    let sceneIndex: Int

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.white.opacity(0.72))
                .frame(width: 86, height: 86)
                .rotationEffect(.degrees(sceneIndex.isMultiple(of: 2) ? -5 : 5))
                .shadow(color: .black.opacity(0.08), radius: 7, y: 4)

            Image(systemName: symbol)
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(sceneIndex.isMultiple(of: 2) ? SensayTheme.coral : SensayTheme.sage)
        }
        .accessibilityHidden(true)
    }
}

struct StoryWorldPreview: View {
    let world: StoryWorld

    var body: some View {
        StoryIllustrationView(world: world, moodSymbol: nil)
            .frame(height: 116)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(alignment: .bottomLeading) {
                Label(world.title, systemImage: world.symbol)
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(.black.opacity(0.34), in: Capsule())
                    .padding(8)
            }
    }
}

struct StoryWorldEnvironmentView: View {
    let world: StoryWorld
    var sceneIndex = 0

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(
                    colors: world.backgroundColors,
                    startPoint: .top,
                    endPoint: .bottom
                )

                worldDetails(size: proxy.size)
            }
        }
    }

    @ViewBuilder
    private func worldDetails(size: CGSize) -> some View {
        switch world {
        case .magic:
            Circle()
                .fill(SensayTheme.honey.opacity(0.70))
                .frame(width: size.width * 0.18)
                .offset(x: size.width * 0.31, y: -size.height * 0.28)

            FlowingHill(phase: phase)
                .fill(SensayTheme.lavender.opacity(0.78))
                .frame(height: size.height * 0.42)
                .offset(y: size.height * 0.31)

            HStack(spacing: size.width * 0.13) {
                ForEach(0..<4, id: \.self) { index in
                    Image(systemName: index.isMultiple(of: 2) ? "sparkle" : "star.fill")
                        .font(.system(size: 13 + CGFloat(index * 2)))
                        .foregroundStyle(.white.opacity(0.78))
                        .offset(y: CGFloat((index + sceneIndex) % 3) * 14)
                }
            }
            .offset(y: -size.height * 0.18)

        case .woodland:
            Circle()
                .fill(SensayTheme.honey.opacity(0.76))
                .frame(width: size.width * 0.16)
                .offset(x: -size.width * 0.31, y: -size.height * 0.28)

            FlowingHill(phase: phase)
                .fill(Color(red: 0.56, green: 0.72, blue: 0.48))
                .frame(height: size.height * 0.46)
                .offset(y: size.height * 0.28)

            FlowingHill(phase: phase + 0.33)
                .fill(Color(red: 0.35, green: 0.57, blue: 0.38))
                .frame(height: size.height * 0.31)
                .offset(y: size.height * 0.40)

            HStack(spacing: size.width * 0.22) {
                MiniTree(color: SensayTheme.sage)
                MiniTree(color: Color(red: 0.31, green: 0.54, blue: 0.37))
                MiniTree(color: SensayTheme.sage)
            }
            .offset(x: sceneIndex.isMultiple(of: 2) ? -30 : 34, y: size.height * 0.08)

        case .ocean:
            ForEach(0..<3, id: \.self) { index in
                WaveLine()
                    .stroke(.white.opacity(0.34 - Double(index) * 0.06), lineWidth: 4)
                    .frame(height: 34)
                    .offset(y: size.height * (0.06 + CGFloat(index) * 0.13))
            }

            HStack(spacing: size.width * 0.17) {
                SeaPlant(color: SensayTheme.sage)
                SeaPlant(color: SensayTheme.coral)
                SeaPlant(color: SensayTheme.lavender)
            }
            .offset(y: size.height * 0.38)

            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .stroke(.white.opacity(0.52), lineWidth: 2)
                    .frame(width: 10 + CGFloat(index * 3))
                    .offset(
                        x: CGFloat((index * 71 + sceneIndex * 29) % 240) - 120,
                        y: CGFloat((index * 43) % 150) - 120
                    )
            }

        case .vehicles:
            Circle()
                .fill(SensayTheme.honey.opacity(0.88))
                .frame(width: size.width * 0.16)
                .offset(x: -size.width * 0.31, y: -size.height * 0.28)

            FlowingHill(phase: phase)
                .fill(SensayTheme.sage.opacity(0.78))
                .frame(height: size.height * 0.42)
                .offset(y: size.height * 0.28)

            RoundedRectangle(cornerRadius: 10)
                .fill(Color(red: 0.30, green: 0.33, blue: 0.34))
                .frame(width: size.width * 1.15, height: size.height * 0.23)
                .overlay {
                    HStack(spacing: 20) {
                        ForEach(0..<6, id: \.self) { _ in
                            Capsule().fill(.white.opacity(0.76)).frame(width: 24, height: 4)
                        }
                    }
                }
                .rotationEffect(.degrees(sceneIndex.isMultiple(of: 2) ? -3 : 3))
                .offset(y: size.height * 0.39)

        case .space:
            ForEach(0..<12, id: \.self) { index in
                Circle()
                    .fill(.white.opacity(0.54 + Double(index % 3) * 0.13))
                    .frame(width: CGFloat(3 + index % 3))
                    .offset(
                        x: CGFloat((index * 67 + sceneIndex * 31) % 330) - 165,
                        y: CGFloat((index * 41 + 17) % 250) - 125
                    )
            }

            PlanetView()
                .frame(width: size.width * 0.28)
                .offset(x: size.width * 0.31, y: -size.height * 0.25)

            Ellipse()
                .fill(Color(red: 0.25, green: 0.28, blue: 0.49).opacity(0.84))
                .frame(width: size.width * 1.25, height: size.height * 0.31)
                .offset(y: size.height * 0.45)

        case .neighborhood:
            Circle()
                .fill(SensayTheme.honey)
                .frame(width: size.width * 0.15)
                .offset(x: size.width * 0.32, y: -size.height * 0.28)

            FlowingHill(phase: phase)
                .fill(Color(red: 0.59, green: 0.75, blue: 0.51))
                .frame(height: size.height * 0.38)
                .offset(y: size.height * 0.34)

            HStack(alignment: .bottom, spacing: 22) {
                MiniHouse(color: SensayTheme.coral)
                MiniHouse(color: SensayTheme.honey)
                MiniHouse(color: SensayTheme.lavender)
            }
            .offset(x: sceneIndex.isMultiple(of: 2) ? -44 : 42, y: size.height * 0.18)
        }
    }

    private var phase: CGFloat {
        CGFloat(sceneIndex % 5) * 0.17
    }
}

private struct FlowingHill: Shape {
    let phase: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.height * (0.36 + phase * 0.08)))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.height * (0.28 + phase * 0.05)),
            control1: CGPoint(x: rect.width * 0.27, y: rect.height * (0.02 + phase * 0.08)),
            control2: CGPoint(x: rect.width * 0.63, y: rect.height * (0.66 - phase * 0.10))
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct WaveLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.midY),
            control1: CGPoint(x: rect.width * 0.16, y: rect.minY),
            control2: CGPoint(x: rect.width * 0.34, y: rect.maxY)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.midY),
            control1: CGPoint(x: rect.width * 0.66, y: rect.minY),
            control2: CGPoint(x: rect.width * 0.84, y: rect.maxY)
        )
        return path
    }
}

private struct MiniTree: View {
    let color: Color

    var body: some View {
        VStack(spacing: -8) {
            Circle().fill(color).frame(width: 55, height: 55)
            RoundedRectangle(cornerRadius: 4).fill(Color.brown.opacity(0.58)).frame(width: 11, height: 38)
        }
    }
}

private struct SeaPlant: View {
    let color: Color

    var body: some View {
        HStack(alignment: .bottom, spacing: 3) {
            Capsule().fill(color).frame(width: 9, height: 48).rotationEffect(.degrees(-13))
            Capsule().fill(color).frame(width: 9, height: 65)
            Capsule().fill(color).frame(width: 9, height: 43).rotationEffect(.degrees(16))
        }
    }
}

private struct PlanetView: View {
    var body: some View {
        ZStack {
            Circle().fill(SensayTheme.lavender)
            Ellipse()
                .stroke(SensayTheme.honey.opacity(0.92), lineWidth: 7)
                .frame(width: 94, height: 30)
                .rotationEffect(.degrees(-14))
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

private struct MiniHouse: View {
    let color: Color

    var body: some View {
        VStack(spacing: -4) {
            Image(systemName: "triangle.fill")
                .font(.system(size: 47))
                .foregroundStyle(color.opacity(0.82))
            RoundedRectangle(cornerRadius: 5)
                .fill(color)
                .frame(width: 54, height: 46)
                .overlay {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(.white.opacity(0.72))
                        .frame(width: 13, height: 24)
                        .offset(y: 11)
                }
        }
    }
}

private extension StoryWorld {
    var backgroundColors: [Color] {
        switch self {
        case .magic:
            [Color(red: 0.35, green: 0.25, blue: 0.58), Color(red: 0.76, green: 0.58, blue: 0.82)]
        case .woodland:
            [Color(red: 0.64, green: 0.82, blue: 0.82), Color(red: 0.76, green: 0.88, blue: 0.67)]
        case .ocean:
            [Color(red: 0.26, green: 0.65, blue: 0.82), Color(red: 0.10, green: 0.43, blue: 0.61)]
        case .vehicles:
            [Color(red: 0.52, green: 0.78, blue: 0.90), Color(red: 0.94, green: 0.82, blue: 0.57)]
        case .space:
            [Color(red: 0.08, green: 0.10, blue: 0.24), Color(red: 0.24, green: 0.22, blue: 0.48)]
        case .neighborhood:
            [Color(red: 0.56, green: 0.79, blue: 0.89), Color(red: 0.94, green: 0.76, blue: 0.57)]
        }
    }
}

import SwiftUI

enum SensayTheme {
    static let ink = Color(red: 0.19, green: 0.22, blue: 0.22)
    static let secondaryInk = Color(red: 0.38, green: 0.40, blue: 0.39)
    static let paper = Color(red: 0.98, green: 0.96, blue: 0.91)
    static let coral = Color(red: 0.82, green: 0.39, blue: 0.35)
    static let sage = Color(red: 0.43, green: 0.64, blue: 0.48)
    static let sky = Color(red: 0.39, green: 0.67, blue: 0.77)
    static let honey = Color(red: 0.91, green: 0.66, blue: 0.27)
    static let lavender = Color(red: 0.62, green: 0.53, blue: 0.76)
    static let readerBackground = Color(red: 0.22, green: 0.25, blue: 0.25)

    static func colors(for palette: PagePalette) -> [Color] {
        switch palette {
        case .peach: [Color(red: 0.98, green: 0.80, blue: 0.71), Color(red: 0.88, green: 0.57, blue: 0.52)]
        case .sage: [Color(red: 0.80, green: 0.90, blue: 0.76), Color(red: 0.55, green: 0.73, blue: 0.57)]
        case .sky: [Color(red: 0.77, green: 0.90, blue: 0.94), Color(red: 0.49, green: 0.73, blue: 0.82)]
        case .lavender: [Color(red: 0.88, green: 0.82, blue: 0.94), Color(red: 0.67, green: 0.57, blue: 0.80)]
        case .honey: [Color(red: 0.98, green: 0.89, blue: 0.65), Color(red: 0.91, green: 0.70, blue: 0.35)]
        }
    }
}

struct SensayBackground: View {
    var body: some View {
        SensayTheme.paper
            .overlay(alignment: .topTrailing) {
                Circle()
                    .fill(SensayTheme.honey.opacity(0.24))
                    .frame(width: 240, height: 240)
                    .offset(x: 90, y: -100)
            }
            .overlay(alignment: .bottomLeading) {
                Circle()
                    .fill(SensayTheme.sky.opacity(0.20))
                    .frame(width: 220, height: 220)
                    .offset(x: -100, y: 100)
            }
            .ignoresSafeArea()
    }
}

struct SensayLogo: View {
    var compact = false

    var body: some View {
        HStack(spacing: 10) {
            SensayBrandMark(showsBackground: true)
                .frame(width: compact ? 40 : 52, height: compact ? 40 : 52)

            Text("Sensay Kids")
                .font(.system(size: compact ? 24 : 32, weight: .bold, design: .rounded))
                .foregroundStyle(SensayTheme.ink)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Sensay Kids")
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(SensayTheme.coral.opacity(configuration.isPressed ? 0.75 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
    }
}

struct SensayCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(18)
            .background(.white.opacity(0.78))
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.9), lineWidth: 1)
            }
    }
}

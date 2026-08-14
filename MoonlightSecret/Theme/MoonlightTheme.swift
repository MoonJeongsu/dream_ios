import SwiftUI

enum MoonlightTheme {
    static let midnight = Color(red: 7 / 255, green: 11 / 255, blue: 32 / 255)
    static let deepIndigo = Color(red: 16 / 255, green: 24 / 255, blue: 59 / 255)
    static let moonSilver = Color(red: 233 / 255, green: 231 / 255, blue: 255 / 255)
    static let moonGlow = Color(red: 200 / 255, green: 197 / 255, blue: 255 / 255)
    static let lavender = Color(red: 170 / 255, green: 162 / 255, blue: 232 / 255)
    static let mist = Color(red: 185 / 255, green: 187 / 255, blue: 211 / 255)
    static let glass = Color(red: 23 / 255, green: 29 / 255, blue: 66 / 255)
}

struct MoonlightBackground<Content: View>: View {
    @ViewBuilder var content: () -> Content

    private let stars: [(CGFloat, CGFloat)] = [
        (0.08, 0.12), (0.22, 0.28), (0.39, 0.08), (0.57, 0.19), (0.78, 0.10),
        (0.91, 0.31), (0.15, 0.57), (0.72, 0.63), (0.88, 0.82), (0.31, 0.88),
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [MoonlightTheme.midnight, MoonlightTheme.deepIndigo, MoonlightTheme.midnight],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            GeometryReader { geo in
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [MoonlightTheme.lavender.opacity(0.18), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: geo.size.width * 0.62
                        )
                    )
                    .frame(width: geo.size.width * 1.2, height: geo.size.width * 1.2)
                    .position(x: geo.size.width * 0.78, y: geo.size.height * 0.08)

                ForEach(Array(stars.enumerated()), id: \.offset) { index, star in
                    Circle()
                        .fill(MoonlightTheme.moonSilver.opacity(index % 3 == 0 ? 0.72 : 0.38))
                        .frame(width: index % 3 == 0 ? 3 : 2, height: index % 3 == 0 ? 3 : 2)
                        .position(x: geo.size.width * star.0, y: geo.size.height * star.1)
                }
            }
            .ignoresSafeArea()

            content()
        }
    }
}

struct MoonlightHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            CrescentMoonView()
                .frame(width: 50, height: 50)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 28, weight: .bold, design: .serif))
                    .foregroundStyle(MoonlightTheme.moonSilver)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(MoonlightTheme.mist)
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
    }
}

struct GlassCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .background(MoonlightTheme.glass.opacity(0.92))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(MoonlightTheme.moonGlow.opacity(0.35), lineWidth: 1)
            )
    }
}

struct CrescentMoonView: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.white, MoonlightTheme.moonGlow],
                        center: .center,
                        startRadius: 0,
                        endRadius: 20
                    )
                )
            Circle()
                .fill(MoonlightTheme.deepIndigo)
                .offset(x: 10, y: -3)
                .scaleEffect(0.92)
            Circle()
                .fill(.white)
                .frame(width: 3, height: 3)
                .offset(x: 14, y: -8)
        }
    }
}

struct MoonlightTextField: View {
    let label: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundStyle(MoonlightTheme.mist)
            TextField("", text: $text)
                .keyboardType(keyboardType)
                .padding(12)
                .background(MoonlightTheme.glass.opacity(0.55))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(MoonlightTheme.mist.opacity(0.45), lineWidth: 1)
                )
                .foregroundStyle(MoonlightTheme.moonSilver)
        }
    }
}

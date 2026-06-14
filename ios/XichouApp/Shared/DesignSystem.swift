import SwiftUI

enum WeddingPalette {
    static let background = Color(red: 0.98, green: 0.95, blue: 0.92)
    static let blush = Color(red: 0.94, green: 0.78, blue: 0.71)
    static let surface = Color.white.opacity(0.92)
    static let card = Color(red: 0.99, green: 0.97, blue: 0.95)
    static let accent = Color(red: 0.73, green: 0.39, blue: 0.29)
    static let accentSoft = Color(red: 0.95, green: 0.87, blue: 0.82)
    static let sage = Color(red: 0.55, green: 0.63, blue: 0.53)
    static let gold = Color(red: 0.79, green: 0.66, blue: 0.37)
    static let ink = Color(red: 0.19, green: 0.14, blue: 0.12)
    static let muted = Color(red: 0.47, green: 0.41, blue: 0.37)
    static let success = Color(red: 0.28, green: 0.54, blue: 0.38)
    static let warning = Color(red: 0.72, green: 0.48, blue: 0.16)

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.99, green: 0.97, blue: 0.94),
                Color(red: 0.95, green: 0.86, blue: 0.81),
                Color(red: 0.99, green: 0.98, blue: 0.96)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct WeddingScreen<Content: View>: View {
    let title: String
    @EnvironmentObject private var appModel: AppModel
    @ViewBuilder var content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                content
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 32)
        }
        .background(WeddingPalette.backgroundGradient.ignoresSafeArea())
        .navigationTitle(title)
        .refreshable {
            await appModel.refresh()
        }
#if os(iOS)
        .navigationBarTitleDisplayMode(.large)
#endif
    }
}

struct WeddingCard<Content: View>: View {
    let title: String?
    let subtitle: String?
    @ViewBuilder var content: Content

    init(title: String? = nil, subtitle: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let title {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(WeddingPalette.ink)

                    if let subtitle {
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundStyle(WeddingPalette.muted)
                    }
                }
            }

            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    Color.white.opacity(0.96),
                    WeddingPalette.card.opacity(0.94)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.74), lineWidth: 1)
        )
        .shadow(color: WeddingPalette.accent.opacity(0.08), radius: 20, y: 10)
    }
}

struct BadgeChip: View {
    let title: String
    let tint: Color

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(tint.opacity(0.12))
            .clipShape(Capsule())
    }
}

struct MetricTile: View {
    let title: String
    let value: String
    let footnote: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(WeddingPalette.muted)
            Text(value)
                .font(.title2.weight(.bold))
                .foregroundStyle(WeddingPalette.ink)
            Text(footnote)
                .font(.caption)
                .foregroundStyle(WeddingPalette.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(WeddingPalette.card)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.65), lineWidth: 1)
        )
    }
}

struct SectionHeader: View {
    let eyebrow: String
    let title: String
    let subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(eyebrow.uppercased())
                .font(.caption.weight(.bold))
                .foregroundStyle(WeddingPalette.accent)
            Text(title)
                .font(.title2.weight(.bold))
                .foregroundStyle(WeddingPalette.ink)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(WeddingPalette.muted)
            }
        }
    }
}

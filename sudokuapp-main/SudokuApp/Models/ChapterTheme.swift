import SwiftUI

/// Dekorationsebenen, die hinter dem Spielfeld gezeichnet werden.
enum ThemeLayer: Equatable {
    case snow(Int), stars(Int), lights, pines, snowHills
    case blossoms(Int), flowers(Int), leaves(Int), meadow, clouds, sun
}

struct ThemeDecoration: Equatable {
    var layers: [ThemeLayer]
    var seed: UInt64
    /// Grundfarbe für Schnee/Funkeln (hell auf dunklem, eisblau auf hellem Grund).
    var ink: Color
}

/// Visuelle Themes pro Kapitel. Kapitel 1 = Winter/Weihnachten, Kapitel 2 = Frühling.
/// Andere Kapitel haben kein Theme und nutzen den ausgewählten Skin.
/// Ändert nur die Optik – Level, Rätsel, Freischaltung bleiben unberührt.
enum ChapterTheme {

    private struct Palette {
        let gradient: [UInt32]
        let dark: Bool
        let surface: UInt32
        let line: UInt32
        let accent: UInt32
        let tile: UInt32
        let ink: UInt32
        let layers: [ThemeLayer]
    }

    private static let winter: [Palette] = [
        Palette(gradient: [0xF4F9FF, 0xD6E8F8], dark: false, surface: 0xFFFFFF, line: 0x1E3A5F,
                accent: 0x2563A8, tile: 0x3B82C4, ink: 0x9CC3E6, layers: [.snow(14), .snowHills]),
        Palette(gradient: [0xEAF4FD, 0xC5DEF3], dark: false, surface: 0xF9FCFF, line: 0x1E3A5F,
                accent: 0xB3262E, tile: 0x2F7A57, ink: 0x9CC3E6, layers: [.snowHills, .pines, .snow(12)]),
        Palette(gradient: [0xDDEBF9, 0xAFCBE8], dark: false, surface: 0xF7FBFF, line: 0x1B3556,
                accent: 0x1F6B4A, tile: 0x4A78B5, ink: 0xFFFFFF, layers: [.stars(5), .snowHills, .pines, .snow(16)]),
        Palette(gradient: [0xBCD3EE, 0x8FB0DA], dark: false, surface: 0xF5F9FF, line: 0x17304F,
                accent: 0xB3262E, tile: 0x3E63A0, ink: 0xFFFFFF, layers: [.lights, .snowHills, .pines, .snow(12)]),
        Palette(gradient: [0x1B2D52, 0x0F1B36], dark: true, surface: 0x17264A, line: 0xC5D8F5,
                accent: 0xF2C14E, tile: 0x34508C, ink: 0xFFFFFF, layers: [.stars(14), .pines, .snow(10)]),
        Palette(gradient: [0x152447, 0x0A1329], dark: true, surface: 0x14223F, line: 0xC5D8F5,
                accent: 0xFF9A9A, tile: 0x2D4A85, ink: 0xFFFFFF, layers: [.lights, .stars(10), .snowHills, .pines, .snow(10)]),
        Palette(gradient: [0x0E1A38, 0x060C1E], dark: true, surface: 0x111E3A, line: 0xE3EEFF,
                accent: 0xF5CF6B, tile: 0x7A5C0B, ink: 0xFFFFFF, layers: [.stars(22), .lights, .snowHills, .pines, .snow(14)])
    ]

    private static let spring: [Palette] = [
        Palette(gradient: [0xFFF9E8, 0xE4F4DC], dark: false, surface: 0xFFFEF8, line: 0x3B4A2F,
                accent: 0x2E7D4F, tile: 0x4C9A6A, ink: 0xA8D5A2, layers: [.clouds, .meadow, .leaves(8)]),
        Palette(gradient: [0xFFEFF3, 0xFBD9E4], dark: false, surface: 0xFFFCFD, line: 0x5A2E3E,
                accent: 0xC2185B, tile: 0xD2638B, ink: 0xF4A6C0, layers: [.blossoms(14), .meadow]),
        Palette(gradient: [0xE7F4FD, 0xCDEBF8], dark: false, surface: 0xFCFEFF, line: 0x1F4560,
                accent: 0x1E6FB8, tile: 0x4E94C8, ink: 0xFFFFFF, layers: [.sun, .clouds, .meadow, .flowers(8)]),
        Palette(gradient: [0xFFF7CF, 0xFDE9A0], dark: false, surface: 0xFFFDF2, line: 0x5C4A12,
                accent: 0xB26A00, tile: 0xA8740F, ink: 0xFFFFFF, layers: [.sun, .meadow, .flowers(10)]),
        Palette(gradient: [0xEAF7E1, 0xCBE8B8], dark: false, surface: 0xFAFFF6, line: 0x24441F,
                accent: 0x2E7D32, tile: 0x4E9A4A, ink: 0x8CC184, layers: [.leaves(14), .meadow, .flowers(6)]),
        Palette(gradient: [0xFBE8F4, 0xE2D6F5], dark: false, surface: 0xFFFAFE, line: 0x4A2B63,
                accent: 0x7B3FB8, tile: 0x9A6BC9, ink: 0xF4A6C0, layers: [.clouds, .blossoms(16), .meadow]),
        Palette(gradient: [0xFFF1D0, 0xFAD7E3], dark: false, surface: 0xFFFDF8, line: 0x5A3A2A,
                accent: 0xC0451F, tile: 0xD9683F, ink: 0xFFFFFF, layers: [.sun, .clouds, .meadow, .blossoms(10), .flowers(8)])
    ]

    private static func palette(for level: CampaignLevel) -> (Palette, Int)? {
        let first = CampaignCatalog.levels.first { $0.chapter == level.chapter }?.id ?? level.id
        let i = level.id - first
        switch level.chapter.id {
        case 1: return i < winter.count ? (winter[i], i) : nil
        case 2: return i < spring.count ? (spring[i], i) : nil
        default: return nil
        }
    }

    /// Voller Spielstil für ein Level (nil ⇒ kein Theme, Skin gilt).
    static func skin(for level: CampaignLevel) -> BackgroundSkin? {
        guard let (p, i) = palette(for: level) else { return nil }
        return BackgroundSkin(
            id: "chapter.\(level.chapter.id).level.\(level.id)",
            name: level.title, subtitle: "", unlock: .free,
            scheme: p.dark ? .dark : .light,
            gradient: p.gradient.map { Color(hex: $0) },
            boardSurface: Color(hex: p.surface),
            gridLine: Color(hex: p.line),
            accent: Color(hex: p.accent),
            decoration: ThemeDecoration(layers: p.layers,
                                        seed: UInt64(level.chapter.id * 100 + i) &* 31 &+ 7,
                                        ink: Color(hex: p.ink)))
    }

    /// Farbe für die Levelnummer-Kachel in der Kapitelübersicht.
    static func tile(for level: CampaignLevel) -> Color? {
        palette(for: level).map { Color(hex: $0.0.tile) }
    }

    struct Banner {
        let gradient: [Color]
        let textColor: Color
        let decoration: ThemeDecoration
    }

    static func banner(for chapter: CampaignChapter) -> Banner? {
        switch chapter.id {
        case 1:
            return Banner(gradient: [Color(hex: 0x2B4C86), Color(hex: 0x14264F)],
                          textColor: .white,
                          decoration: ThemeDecoration(layers: [.stars(8), .lights, .snow(14)],
                                                      seed: 11, ink: .white))
        case 2:
            return Banner(gradient: [Color(hex: 0xFFF1D0), Color(hex: 0xF9D5E2)],
                          textColor: Color(hex: 0x4A2E3A),
                          decoration: ThemeDecoration(layers: [.sun, .blossoms(10), .flowers(5)],
                                                      seed: 23, ink: Color(hex: 0xF4A6C0)))
        default:
            return nil
        }
    }
}

// MARK: - Zeichnen

/// Dezente Dekoration hinter dem Spielfeld. Statisch (keine Animation) und mit
/// festem Seed, damit jedes Level immer gleich aussieht.
struct ThemeDecorationView: View {
    let decoration: ThemeDecoration

    private struct Particle: Identifiable {
        let id: Int
        let x: CGFloat, y: CGFloat, scale: CGFloat, rotation: Double
    }

    private func scatter(_ count: Int, salt: UInt64) -> [Particle] {
        var g = SeededGenerator(seed: decoration.seed &+ salt &* 977)
        return (0..<count).map { i in
            Particle(id: i,
                     x: CGFloat.random(in: 0...1, using: &g),
                     y: CGFloat.random(in: 0...1, using: &g),
                     scale: CGFloat.random(in: 0.5...1, using: &g),
                     rotation: Double.random(in: 0...360, using: &g))
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(Array(decoration.layers.enumerated()), id: \.offset) { index, layer in
                    layerView(layer, size: geo.size, salt: UInt64(index + 1))
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func layerView(_ layer: ThemeLayer, size: CGSize, salt: UInt64) -> some View {
        switch layer {
        case .snow(let n):
            particles(n, size, salt) { p in
                Image(systemName: "snowflake").font(.system(size: 9 + 13 * p.scale))
                    .foregroundColor(decoration.ink.opacity(0.9))
            }
        case .stars(let n):
            particles(n, size, salt) { p in
                Image(systemName: p.id % 3 == 0 ? "sparkle" : "star.fill")
                    .font(.system(size: 7 + 10 * p.scale))
                    .foregroundColor(Color(hex: 0xF6D56A))
            }
        case .leaves(let n):
            particles(n, size, salt) { p in
                Image(systemName: "leaf.fill").font(.system(size: 12 + 12 * p.scale))
                    .foregroundColor(Color(hex: p.id % 2 == 0 ? 0x7CB86F : 0xA6D18B))
            }
        case .blossoms(let n):
            particles(n, size, salt) { p in
                FlowerView(petal: Color(hex: p.id % 2 == 0 ? 0xF7B6CC : 0xFAD0DF),
                           center: Color(hex: 0xF3D36B), size: 12 + 12 * p.scale)
            }
        case .flowers(let n):
            particles(n, size, salt, bottomBias: true) { p in
                FlowerView(petal: [Color(hex: 0xFFFFFF), Color(hex: 0xF7B6CC), Color(hex: 0xF6D56A)][p.id % 3],
                           center: Color(hex: 0xE59B2D), size: 14 + 12 * p.scale)
            }
        case .lights:
            GarlandView().frame(width: size.width, height: size.height, alignment: .top)
        case .pines:
            pines(size)
        case .snowHills:
            HillShape(tall: 0.55).fill(Color.white.opacity(0.85))
                .frame(width: size.width, height: size.height * 0.18)
                .position(x: size.width / 2, y: size.height - size.height * 0.09)
        case .meadow:
            ZStack {
                HillShape(tall: 0.35).fill(Color(hex: 0xBFE0A8))
                HillShape(tall: 0.75).fill(Color(hex: 0x9ACF86).opacity(0.8)).offset(y: 10)
            }
            .frame(width: size.width, height: size.height * 0.17)
            .position(x: size.width / 2, y: size.height - size.height * 0.085)
        case .clouds:
            CloudView().frame(width: 110, height: 40).position(x: size.width * 0.22, y: size.height * 0.1)
            CloudView().frame(width: 80, height: 30).position(x: size.width * 0.78, y: size.height * 0.2)
        case .sun:
            Circle().fill(Color(hex: 0xFFD966)).frame(width: 70, height: 70)
                .shadow(color: Color(hex: 0xFFD966).opacity(0.6), radius: 18)
                .position(x: size.width * 0.86, y: size.height * 0.09)
        }
    }

    private func particles<V: View>(_ n: Int, _ size: CGSize, _ salt: UInt64,
                                    bottomBias: Bool = false,
                                    @ViewBuilder content: @escaping (Particle) -> V) -> some View {
        ZStack {
            ForEach(scatter(n, salt: salt)) { p in
                content(p)
                    .rotationEffect(.degrees(p.rotation))
                    .position(x: p.x * size.width,
                              y: bottomBias ? size.height * (0.72 + 0.26 * p.y) : p.y * size.height)
            }
        }
    }

    private func pines(_ size: CGSize) -> some View {
        let xs: [CGFloat] = [0.06, 0.2, 0.86, 0.95, 0.74]
        return ZStack {
            ForEach(0..<xs.count, id: \.self) { i in
                let h = size.height * (i % 2 == 0 ? 0.13 : 0.1)
                PineShape().fill(Color(hex: i % 2 == 0 ? 0x2F6B52 : 0x3F7F62))
                    .frame(width: h * 0.7, height: h)
                    .position(x: xs[i] * size.width, y: size.height - size.height * 0.1 - h * 0.35)
            }
        }
    }
}

private struct PineShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        for i in 0..<3 {
            let top = r.minY + r.height * 0.24 * CGFloat(i)
            let bottom = top + r.height * 0.4
            let half = r.width * (0.3 + 0.2 * CGFloat(i))
            p.move(to: CGPoint(x: r.midX, y: top))
            p.addLine(to: CGPoint(x: r.midX - half, y: bottom))
            p.addLine(to: CGPoint(x: r.midX + half, y: bottom))
            p.closeSubpath()
        }
        p.addRect(CGRect(x: r.midX - r.width * 0.06, y: r.height * 0.88,
                         width: r.width * 0.12, height: r.height * 0.12))
        return p
    }
}

private struct HillShape: Shape {
    var tall: CGFloat
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.height * (1 - tall) + r.height * 0.2))
        p.addCurve(to: CGPoint(x: r.maxX, y: r.height * (1 - tall)),
                   control1: CGPoint(x: r.width * 0.3, y: r.minY),
                   control2: CGPoint(x: r.width * 0.65, y: r.height * 0.7))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

private struct FlowerView: View {
    let petal: Color
    let center: Color
    let size: CGFloat
    var body: some View {
        ZStack {
            ForEach(0..<5, id: \.self) { i in
                Capsule().fill(petal)
                    .frame(width: size * 0.36, height: size * 0.5)
                    .offset(y: -size * 0.24)
                    .rotationEffect(.degrees(Double(i) * 72))
            }
            Circle().fill(center).frame(width: size * 0.3, height: size * 0.3)
        }
        .frame(width: size, height: size)
    }
}

private struct CloudView: View {
    var body: some View {
        ZStack {
            Capsule().fill(Color.white.opacity(0.85)).frame(width: 90, height: 24).offset(y: 8)
            Circle().fill(Color.white.opacity(0.85)).frame(width: 34, height: 34).offset(x: -14, y: -2)
            Circle().fill(Color.white.opacity(0.85)).frame(width: 40, height: 40).offset(x: 10, y: -6)
        }
    }
}

/// Dezente Lichterkette am oberen Rand.
private struct GarlandView: View {
    private let colors: [UInt32] = [0xE05A5A, 0xF2C14E, 0x6FBF8E, 0x6FA8E8]
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: 70))
                    p.addQuadCurve(to: CGPoint(x: w, y: 70), control: CGPoint(x: w / 2, y: 130))
                }
                .stroke(Color.black.opacity(0.35), lineWidth: 1.2)
                ForEach(0..<9, id: \.self) { i in
                    let t = CGFloat(i + 1) / 10
                    Circle().fill(Color(hex: colors[i % colors.count]))
                        .frame(width: 9, height: 12)
                        .shadow(color: Color(hex: colors[i % colors.count]).opacity(0.8), radius: 5)
                        .position(x: w * t, y: 70 + 60 * 2 * t * (1 - t) + 6)
                }
            }
        }
    }
}

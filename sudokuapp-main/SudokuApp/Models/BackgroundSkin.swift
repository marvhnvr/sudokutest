import SwiftUI

/// A selectable background theme for the game screens. Light skins force the light
/// colour scheme and dark skins the dark one, so digits and grid lines always keep
/// their contrast regardless of the system appearance.
struct BackgroundSkin: Identifiable, Equatable {

    enum Unlock: Equatable {
        case free
        case playerLevel(Int)
        case stars(Int)
        case coins(Int)        // bought manually with collected coins
    }

    let id: String
    let name: String
    let subtitle: String
    let unlock: Unlock
    /// `nil` follows the system appearance (the classic skin only).
    let scheme: ColorScheme?
    /// Empty ⇒ system grouped background.
    let gradient: [Color]
    let boardSurface: Color?
    let gridLine: Color?
    let accent: Color?

    static func == (lhs: BackgroundSkin, rhs: BackgroundSkin) -> Bool { lhs.id == rhs.id }

    // MARK: Resolved colours

    var backgroundFill: LinearGradient {
        LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    var surface: Color { boardSurface ?? Color(.systemBackground) }
    var line: Color { gridLine ?? Color(.separator) }
    var boxLine: Color { gridLine ?? Color.primary }

    var unlockText: String {
        switch unlock {
        case .free:               return "Available from the start"
        case .playerLevel(let l): return "Requires player level \(l)"
        case .stars(let n):       return "Requires \(n) stars"
        case .coins(let c):       return "Costs \(c) coins"
        }
    }

    // MARK: Catalog

    static let classic = BackgroundSkin(
        id: "classic", name: "Classic", subtitle: "Follows your system appearance",
        unlock: .free, scheme: nil, gradient: [],
        boardSurface: nil, gridLine: nil, accent: nil)

    static let all: [BackgroundSkin] = [
        classic,
        BackgroundSkin(id: "paper", name: "Cream Paper", subtitle: "Warm, newspaper-style ink on paper",
                       unlock: .free, scheme: .light,
                       gradient: [Color(hex: 0xF7F0DF), Color(hex: 0xEBDDB9)],
                       boardSurface: Color(hex: 0xFFFBF0), gridLine: Color(hex: 0x5A4A32),
                       accent: Color(hex: 0x8B5E34)),
        BackgroundSkin(id: "midnight", name: "Midnight Ink", subtitle: "Deep blue night mode",
                       unlock: .playerLevel(3), scheme: .dark,
                       gradient: [Color(hex: 0x0B1026), Color(hex: 0x1B2347)],
                       boardSurface: Color(hex: 0x161C3A), gridLine: Color(hex: 0xAEB8E8),
                       accent: Color(hex: 0x7FA6FF)),
        BackgroundSkin(id: "forest", name: "Forest Moss", subtitle: "Calm sage greens",
                       unlock: .stars(10), scheme: .light,
                       gradient: [Color(hex: 0xE3EBDC), Color(hex: 0xBFD0B4)],
                       boardSurface: Color(hex: 0xF5F9F1), gridLine: Color(hex: 0x2F4A33),
                       accent: Color(hex: 0x3E7C4A)),
        BackgroundSkin(id: "sunrise", name: "Sunrise Sand", subtitle: "Soft peach and desert sand",
                       unlock: .coins(120), scheme: .light,
                       gradient: [Color(hex: 0xFCE9D2), Color(hex: 0xF3C097)],
                       boardSurface: Color(hex: 0xFFF8EE), gridLine: Color(hex: 0x6B3E1F),
                       accent: Color(hex: 0xC8501F)),
        BackgroundSkin(id: "lavender", name: "Lavender Dusk", subtitle: "A quiet purple evening",
                       unlock: .playerLevel(6), scheme: .light,
                       gradient: [Color(hex: 0xE8E1F5), Color(hex: 0xC9BBE8)],
                       boardSurface: Color(hex: 0xFAF7FF), gridLine: Color(hex: 0x3C2F63),
                       accent: Color(hex: 0x6B4FC4)),
        BackgroundSkin(id: "ice", name: "Nordic Ice", subtitle: "Crisp glacier blues",
                       unlock: .stars(25), scheme: .light,
                       gradient: [Color(hex: 0xDCEBF7), Color(hex: 0xB3D1EA)],
                       boardSurface: Color(hex: 0xF4FAFF), gridLine: Color(hex: 0x1F3B57),
                       accent: Color(hex: 0x1F6FB5)),
        BackgroundSkin(id: "ember", name: "Ember Slate", subtitle: "Charcoal with a warm glow",
                       unlock: .coins(400), scheme: .dark,
                       gradient: [Color(hex: 0x1C1C1F), Color(hex: 0x3A2A26)],
                       boardSurface: Color(hex: 0x242427), gridLine: Color(hex: 0xF2C6A8),
                       accent: Color(hex: 0xFF8A4C)),
        BackgroundSkin(id: "obsidian", name: "Obsidian Gold", subtitle: "For true masters of the grid",
                       unlock: .stars(60), scheme: .dark,
                       gradient: [Color(hex: 0x0A0A0C), Color(hex: 0x241D0C)],
                       boardSurface: Color(hex: 0x141416), gridLine: Color(hex: 0xE6C46A),
                       accent: Color(hex: 0xF0C040))
    ]

    static func skin(id: String) -> BackgroundSkin {
        all.first { $0.id == id } ?? classic
    }
}

/// Full-screen background for the active skin.
struct SkinBackground: View {
    let skin: BackgroundSkin
    var body: some View {
        Group {
            if skin.gradient.isEmpty {
                Color(.systemGroupedBackground)
            } else {
                skin.backgroundFill
            }
        }
        .ignoresSafeArea()
    }
}

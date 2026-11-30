import Foundation

/// Persistent XP and coin balance. Player level and rank are derived from XP.
struct PlayerProfile: Codable, Equatable {
    var xp = 0
    var coins = 0

    /// Cumulative XP needed to *reach* `level` (level 1 = 0, 2 = 100, 3 = 300, 4 = 600 …).
    static func xpRequired(forLevel level: Int) -> Int { 50 * level * (level - 1) }

    var level: Int {
        var l = 1
        while xp >= PlayerProfile.xpRequired(forLevel: l + 1) { l += 1 }
        return l
    }

    /// 0…1 progress towards the next player level.
    var levelProgress: Double {
        let lo = PlayerProfile.xpRequired(forLevel: level)
        let hi = PlayerProfile.xpRequired(forLevel: level + 1)
        return Double(xp - lo) / Double(hi - lo)
    }

    var xpToNextLevel: Int { PlayerProfile.xpRequired(forLevel: level + 1) - xp }
    var rank: PlayerRank { PlayerRank.rank(forLevel: level) }
}

enum PlayerRank: String, CaseIterable {
    case rookie = "Rookie"
    case thinker = "Thinker"
    case tactician = "Tactician"
    case strategist = "Strategist"
    case master = "Sudoku Master"

    static func rank(forLevel level: Int) -> PlayerRank {
        switch level {
        case ..<4:   return .rookie
        case 4..<7:  return .thinker
        case 7..<11: return .tactician
        case 11..<16: return .strategist
        default:     return .master
        }
    }

    /// Anzeigename (lokalisiert); `rawValue` bleibt interner Bezeichner.
    var title: String {
        switch self {
        case .rookie:     return L10n.t("rank.rookie")
        case .thinker:    return L10n.t("rank.thinker")
        case .tactician:  return L10n.t("rank.tactician")
        case .strategist: return L10n.t("rank.strategist")
        case .master:     return L10n.t("rank.master")
        }
    }

    var symbol: String {
        switch self {
        case .rookie:     return "leaf.fill"
        case .thinker:    return "lightbulb.fill"
        case .tactician:  return "scope"
        case .strategist: return "flag.fill"
        case .master:     return "crown.fill"
        }
    }
}

import Foundation

/// Rewards earned for one finished game, shown on the completion screen.
struct RewardSummary {
    struct Line: Identifiable {
        let id = UUID()
        let label: String
        let xp: Int
        let coins: Int
    }

    var level: CampaignLevel?
    var stars: Int?                 // campaign only
    var lines: [Line] = []
    var xp = 0
    var coins = 0
    var isReplay = false            // repeated level ⇒ reduced payout
    var oldPlayerLevel = 1
    var newPlayerLevel = 1
    var newRank: PlayerRank?        // set when a rank threshold was crossed
    var unlockedSkins: [BackgroundSkin] = []

    var leveledUp: Bool { newPlayerLevel > oldPlayerLevel }
}

extension Difficulty {
    var xpBase: Int {
        switch self {
        case .easy: return 15
        case .medium: return 30
        case .hard: return 50
        case .expert: return 75
        }
    }
    var coinBase: Int {
        switch self {
        case .easy: return 10
        case .medium: return 20
        case .hard: return 35
        case .expert: return 50
        }
    }
}

enum RewardCalculator {

    /// 3 ★ = within par time, no hints, at most `perfectMistakes` slips.
    /// 2 ★ = within double par, ≤ 2 hints, ≤ 3 mistakes. Otherwise 1 ★ for finishing.
    static func stars(level: CampaignLevel, seconds: Int, hints: Int, mistakes: Int) -> Int {
        if seconds <= level.parSeconds && hints == 0 && mistakes <= level.perfectMistakes { return 3 }
        if seconds <= level.parSeconds * 2 && hints <= 2 && mistakes <= 3 { return 2 }
        return 1
    }

    static func summary(level: CampaignLevel?,
                        difficulty: Difficulty,
                        stars: Int?,
                        hints: Int,
                        mistakes: Int,
                        isFirstClear: Bool) -> RewardSummary {
        var s = RewardSummary(level: level, stars: stars)
        let flawless = hints == 0 && mistakes == 0

        if let level, let stars {
            s.lines.append(.init(label: L10n.t("reward.levelCleared"), xp: level.xpBase, coins: difficulty.coinBase))
            s.lines.append(.init(label: stars == 1 ? L10n.t("reward.star.one") : L10n.t("reward.star.many", stars), xp: stars * 10, coins: stars * 5))
            if flawless { s.lines.append(.init(label: L10n.t("reward.flawless"), xp: 15, coins: 5)) }
            if isFirstClear { s.lines.append(.init(label: L10n.t("reward.firstClear"), xp: 0, coins: 25)) }
        } else {
            s.lines.append(.init(label: L10n.t("reward.puzzleSolved"), xp: difficulty.xpBase, coins: difficulty.coinBase / 2))
            if flawless { s.lines.append(.init(label: L10n.t("reward.flawless"), xp: 10, coins: 5)) }
        }

        var xp = s.lines.reduce(0) { $0 + $1.xp }
        var coins = s.lines.reduce(0) { $0 + $1.coins }
        if level != nil && !isFirstClear {       // replays pay 25 % to discourage farming
            s.isReplay = true
            xp /= 4
            coins /= 4
        }
        s.xp = xp
        s.coins = coins
        return s
    }
}

import Foundation

/// A themed group of campaign levels ("Getting Started", "Logic Builder", …).
struct CampaignChapter: Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String
    let symbol: String
    /// Total stars that open this chapter early, skipping the previous chapter's
    /// remaining levels. `nil` for the first chapter (always open).
    let skipStars: Int?
}

/// One reproducible campaign puzzle. The fixed `seed` guarantees the same grid on
/// every launch; difficulty tightens through clue count, par time and mistake limit.
struct CampaignLevel: Identifiable, Hashable {
    let id: Int                 // 1…count
    let chapter: CampaignChapter
    let title: String
    let difficulty: Difficulty
    let seed: UInt64
    let targetClues: Int
    /// Finish within this time (with the perfect-run conditions) for 3 stars.
    let parSeconds: Int
    /// `nil` = unlimited mistakes. Reaching the limit fails the attempt.
    let mistakeLimit: Int?
    /// Max mistakes still allowed for a 3-star run.
    let perfectMistakes: Int
    let xpBase: Int

    var isChapterOpener: Bool { CampaignCatalog.levels.first { $0.chapter == chapter }?.id == id }
    var next: CampaignLevel? { CampaignCatalog.level(id + 1) }
}

/// The static 30-level campaign.
enum CampaignCatalog {

    static let chapters: [CampaignChapter] = [
        CampaignChapter(id: 1, title: "Getting Started", subtitle: "Learn the ropes",
                        symbol: "leaf.fill", skipStars: nil),
        CampaignChapter(id: 2, title: "Logic Builder", subtitle: "Tighter clues, fewer slips",
                        symbol: "flame.fill", skipStars: 12),
        CampaignChapter(id: 3, title: "Brain Teasers", subtitle: "Sparse grids, strict rules",
                        symbol: "bolt.fill", skipStars: 30),
        CampaignChapter(id: 4, title: "Master Class", subtitle: "No margin for error",
                        symbol: "crown.fill", skipStars: 50)
    ]

    private struct Spec {
        let chapter: Int
        let difficulty: Difficulty
        let clues: (first: Int, last: Int)          // first → last level of the chapter
        let parFactor: (first: Double, last: Double) // × difficulty.parSeconds
        let titles: [String]
    }

    private static let specs: [Spec] = [
        Spec(chapter: 1, difficulty: .easy, clues: (46, 40), parFactor: (1.0, 0.7),
             titles: ["First Steps", "Warm Breeze", "Easy Does It", "Green Light",
                      "Steady Hands", "Clear Sight", "Open Road"]),
        Spec(chapter: 2, difficulty: .medium, clues: (38, 32), parFactor: (0.9, 0.65),
             titles: ["Crossroads", "Sharp Eyes", "Twin Paths", "Quiet Logic",
                      "Chain Reaction", "Narrow Gate", "Deep Focus"]),
        Spec(chapter: 3, difficulty: .hard, clues: (31, 27), parFactor: (0.8, 0.6),
             titles: ["Puzzle Box", "Tangled Roots", "Iron Will", "Hidden Pairs",
                      "Long Shadows", "Knot Theory", "Razor Edge", "Last Riddle"]),
        Spec(chapter: 4, difficulty: .expert, clues: (26, 25), parFactor: (0.75, 0.5),
             titles: ["Ascent", "Cold Fire", "No Mercy", "Mind Maze",
                      "Zero Margin", "Grandmaster's Gate", "Eclipse", "The Final Grid"])
    ]

    static let levels: [CampaignLevel] = {
        var result: [CampaignLevel] = []
        for spec in specs {
            guard let chapter = chapters.first(where: { $0.id == spec.chapter }) else { continue }
            let count = spec.titles.count
            for i in 0..<count {
                let t = count > 1 ? Double(i) / Double(count - 1) : 0
                let id = result.count + 1
                let clues = Int((Double(spec.clues.first)
                                 + Double(spec.clues.last - spec.clues.first) * t).rounded())
                let factor = spec.parFactor.first
                    + (spec.parFactor.last - spec.parFactor.first) * t
                result.append(CampaignLevel(
                    id: id,
                    chapter: chapter,
                    title: spec.titles[i],
                    difficulty: spec.difficulty,
                    seed: 20_240_000 &+ UInt64(id) &* 7_919,
                    targetClues: clues,
                    parSeconds: Int((Double(spec.difficulty.parSeconds) * factor / 15).rounded()) * 15,
                    mistakeLimit: mistakeLimit(chapter: spec.chapter, index: i),
                    perfectMistakes: spec.chapter == 1 ? 1 : 0,
                    xpBase: 30 + id * 5
                ))
            }
        }
        return result
    }()

    private static func mistakeLimit(chapter: Int, index: Int) -> Int? {
        switch chapter {
        case 1:  return index < 3 ? nil : 5
        case 2:  return index < 4 ? 5 : 4
        case 3:  return 3
        default: return index < 4 ? 3 : 2
        }
    }

    static func level(_ id: Int) -> CampaignLevel? { levels.first { $0.id == id } }
    static func levels(in chapter: CampaignChapter) -> [CampaignLevel] {
        levels.filter { $0.chapter == chapter }
    }
    static var maxStars: Int { levels.count * 3 }
}

/// Persisted per-level progress.
struct LevelProgress: Codable, Identifiable, Equatable {
    var id: Int
    var isCompleted = false
    var bestSeconds: Int?
    var stars = 0          // best result, 0…3
    var attempts = 0

    var formattedBest: String? {
        guard let s = bestSeconds else { return nil }
        return String(format: "%02d:%02d", s / 60, s % 60)
    }
}

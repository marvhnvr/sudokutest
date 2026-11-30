import SwiftUI

/// Observable owner of everything the campaign / reward system persists:
/// level progress, XP + coins, unlocked and equipped skins. Stored as JSON in
/// `UserDefaults`, like `ScoreStore`.
@MainActor
final class ProgressionStore: ObservableObject {

    @Published private(set) var levelProgress: [LevelProgress]
    @Published private(set) var profile: PlayerProfile
    @Published private(set) var unlockedSkinIDs: Set<String>
    @Published private(set) var selectedSkinID: String

    private let defaults: UserDefaults
    private enum Keys {
        static let levels = "SudokuApp.levelProgress"
        static let profile = "SudokuApp.playerProfile"
        static let unlocked = "SudokuApp.unlockedSkins"
        static let selected = "SudokuApp.selectedSkin"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        levelProgress = defaults.data(forKey: Keys.levels)
            .flatMap { try? JSONDecoder().decode([LevelProgress].self, from: $0) } ?? []
        profile = defaults.data(forKey: Keys.profile)
            .flatMap { try? JSONDecoder().decode(PlayerProfile.self, from: $0) } ?? PlayerProfile()
        unlockedSkinIDs = Set(defaults.stringArray(forKey: Keys.unlocked) ?? [])
        selectedSkinID = defaults.string(forKey: Keys.selected) ?? BackgroundSkin.classic.id
        _ = refreshSkinUnlocks()
        if !unlockedSkinIDs.contains(selectedSkinID) { selectedSkinID = BackgroundSkin.classic.id }
    }

    // MARK: - Levels

    func progress(for levelID: Int) -> LevelProgress {
        levelProgress.first { $0.id == levelID } ?? LevelProgress(id: levelID)
    }

    var totalStars: Int { levelProgress.reduce(0) { $0 + $1.stars } }
    var completedCount: Int { levelProgress.filter(\.isCompleted).count }

    /// Level 1 is open; others open when the previous level is cleared, or – for the
    /// first level of a chapter – when the chapter's star milestone is reached.
    func isUnlocked(_ level: CampaignLevel) -> Bool {
        if level.id == 1 { return true }
        if progress(for: level.id - 1).isCompleted { return true }
        if level.isChapterOpener, let need = level.chapter.skipStars, totalStars >= need { return true }
        return progress(for: level.id).isCompleted
    }

    func recordAttempt(_ levelID: Int) {
        update(levelID) { $0.attempts += 1 }
    }

    func recordCompletion(levelID: Int, seconds: Int, stars: Int) {
        update(levelID) {
            $0.isCompleted = true
            $0.stars = max($0.stars, stars)
            $0.bestSeconds = min($0.bestSeconds ?? seconds, seconds)
        }
    }

    private func update(_ levelID: Int, _ change: (inout LevelProgress) -> Void) {
        var list = levelProgress
        if let i = list.firstIndex(where: { $0.id == levelID }) {
            change(&list[i])
        } else {
            var p = LevelProgress(id: levelID)
            change(&p)
            list.append(p)
        }
        levelProgress = list
        persist()
    }

    // MARK: - XP & coins

    func award(xp: Int, coins: Int) {
        profile.xp += xp
        profile.coins += coins
        persist()
    }

    // MARK: - Skins

    var selectedSkin: BackgroundSkin { BackgroundSkin.skin(id: selectedSkinID) }

    enum SkinState: Equatable {
        case equipped
        case unlocked
        case lockedAutomatic(String)       // e.g. "Requires player level 3"
        case purchasable(cost: Int, affordable: Bool)
    }

    func state(of skin: BackgroundSkin) -> SkinState {
        if skin.id == selectedSkinID { return .equipped }
        if unlockedSkinIDs.contains(skin.id) { return .unlocked }
        if case .coins(let cost) = skin.unlock {
            return .purchasable(cost: cost, affordable: profile.coins >= cost)
        }
        return .lockedAutomatic(skin.unlockText)
    }

    /// Unlocks every level- or star-gated skin whose condition is now met.
    /// Returns the skins that were newly unlocked.
    @discardableResult
    func refreshSkinUnlocks() -> [BackgroundSkin] {
        var newly: [BackgroundSkin] = []
        for skin in BackgroundSkin.all where !unlockedSkinIDs.contains(skin.id) {
            let met: Bool
            switch skin.unlock {
            case .free:               met = true
            case .playerLevel(let l): met = profile.level >= l
            case .stars(let n):       met = totalStars >= n
            case .coins:              met = false
            }
            if met {
                unlockedSkinIDs.insert(skin.id)
                if skin.unlock != .free { newly.append(skin) }
            }
        }
        persist()
        return newly
    }

    /// Spends coins to unlock a purchasable skin. Returns `true` on success.
    @discardableResult
    func purchase(_ skin: BackgroundSkin) -> Bool {
        guard case .coins(let cost) = skin.unlock,
              !unlockedSkinIDs.contains(skin.id), profile.coins >= cost else { return false }
        profile.coins -= cost
        unlockedSkinIDs.insert(skin.id)
        persist()
        return true
    }

    func equip(_ skin: BackgroundSkin) {
        guard unlockedSkinIDs.contains(skin.id) else { return }
        selectedSkinID = skin.id
        persist()
    }

    // MARK: - Persistence

    private func persist() {
        if let d = try? JSONEncoder().encode(levelProgress) { defaults.set(d, forKey: Keys.levels) }
        if let d = try? JSONEncoder().encode(profile) { defaults.set(d, forKey: Keys.profile) }
        defaults.set(Array(unlockedSkinIDs), forKey: Keys.unlocked)
        defaults.set(selectedSkinID, forKey: Keys.selected)
    }
}

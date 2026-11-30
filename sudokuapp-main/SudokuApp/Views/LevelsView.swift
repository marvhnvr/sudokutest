import SwiftUI

/// Campaign overview: profile summary plus every chapter and level with its
/// state (locked / playable / mastered), stars and best time.
struct LevelsView: View {
    @EnvironmentObject private var viewModel: GameViewModel
    @EnvironmentObject private var progression: ProgressionStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    ProfileCard()
                    ForEach(CampaignCatalog.chapters) { chapter in
                        ChapterSection(chapter: chapter)
                    }
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Campaign")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { SkinsView() } label: { Image(systemName: "paintpalette.fill") }
                        .accessibilityLabel("Skins")
                }
            }
        }
    }
}

private struct ChapterSection: View {
    @EnvironmentObject private var viewModel: GameViewModel
    @EnvironmentObject private var progression: ProgressionStore
    let chapter: CampaignChapter

    var body: some View {
        let levels = CampaignCatalog.levels(in: chapter)
        let stars = levels.reduce(0) { $0 + progression.progress(for: $1.id).stars }
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Chapter \(chapter.id): \(chapter.title)", systemImage: chapter.symbol)
                    .font(.title3.bold())
                Spacer()
                Text("\(stars)/\(levels.count * 3) ★")
                    .font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
            }
            Text(chapter.subtitle).font(.subheadline).foregroundStyle(.secondary)
            if let need = chapter.skipStars, let first = levels.first,
               !progression.isUnlocked(first) {
                Label("Reach \(need) total stars to open this chapter early",
                      systemImage: "lock.open")
                    .font(.caption).foregroundStyle(.secondary)
            }
            ForEach(levels) { level in
                LevelRow(level: level) { viewModel.startLevel(level) }
            }
        }
    }
}

private struct LevelRow: View {
    @EnvironmentObject private var progression: ProgressionStore
    let level: CampaignLevel
    let action: () -> Void

    var body: some View {
        let p = progression.progress(for: level.id)
        let unlocked = progression.isUnlocked(level)
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(unlocked ? level.difficulty.tint : Color.gray.opacity(0.4))
                    if unlocked {
                        Text("\(level.id)").font(.headline.monospacedDigit()).foregroundStyle(.white)
                    } else {
                        Image(systemName: "lock.fill").foregroundStyle(.white)
                    }
                }
                .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 3) {
                    Text(level.title).font(.headline).foregroundStyle(.primary)
                    Text(detail).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    StarRow(count: p.stars, size: 13)
                    Text(p.formattedBest.map { "Best \($0)" } ?? status(p, unlocked))
                        .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
            .opacity(unlocked ? 1 : 0.6)
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
    }

    private var detail: String {
        let limit = level.mistakeLimit.map { "max \($0) mistakes" } ?? "no mistake limit"
        return "\(level.difficulty.title) · ★★★ \(level.parSeconds / 60):\(String(format: "%02d", level.parSeconds % 60)) · \(limit)"
    }

    private func status(_ p: LevelProgress, _ unlocked: Bool) -> String {
        if p.isCompleted { return "Mastered" }
        return unlocked ? "Ready" : "Locked"
    }
}

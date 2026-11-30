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
            .navigationTitle(L10n.t("levels.title"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { SkinsView() } label: { Image(systemName: "paintpalette.fill") }
                        .accessibilityLabel(L10n.t("skins.title"))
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
            header(stars: stars, total: levels.count * 3)
            if let need = chapter.skipStars, let first = levels.first,
               !progression.isUnlocked(first) {
                Label(L10n.t("levels.skipHint", need),
                      systemImage: "lock.open")
                    .font(.caption).foregroundStyle(.secondary)
            }
            ForEach(levels) { level in
                LevelRow(level: level) { viewModel.startLevel(level) }
            }
        }
    }

    /// Kapitelkopf – mit Thema (Winter/Frühling) als Verlaufsbanner, sonst schlicht.
    @ViewBuilder
    private func header(stars: Int, total: Int) -> some View {
        let banner = ChapterTheme.banner(for: chapter)
        let titleColor: Color = banner?.textColor ?? .primary
        let subColor: Color = banner?.textColor.opacity(0.8) ?? .secondary
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Label(L10n.t("levels.chapter", chapter.id, chapter.title), systemImage: chapter.symbol)
                    .font(.title3.bold())
                    .foregroundColor(titleColor)
                Spacer()
                Text("\(stars)/\(total) ★")
                    .font(.subheadline.monospacedDigit()).foregroundColor(subColor)
            }
            Text(chapter.subtitle).font(.subheadline).foregroundColor(subColor)
        }
        .padding(banner == nil ? 0 : 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            if let banner {
                ZStack {
                    LinearGradient(colors: banner.gradient, startPoint: .topLeading, endPoint: .bottomTrailing)
                    ThemeDecorationView(decoration: banner.decoration).opacity(0.7)
                }
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
    }
}

private struct LevelRow: View {
    @EnvironmentObject private var progression: ProgressionStore
    @Environment(\.colorScheme) private var colorScheme
    let level: CampaignLevel
    let action: () -> Void

    var body: some View {
        let p = progression.progress(for: level.id)
        let unlocked = progression.isUnlocked(level)
        let themed = ChapterTheme.skin(for: level)
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(unlocked ? (ChapterTheme.tile(for: level) ?? level.difficulty.tint) : Color.gray.opacity(0.4))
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
                    Text(p.formattedBest.map { L10n.t("levels.best", $0) } ?? status(p, unlocked))
                        .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .background(themed?.surface ?? Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 14))
            .environment(\.colorScheme, themed?.scheme ?? colorScheme)
            .opacity(unlocked ? 1 : 0.6)
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
    }

    private var detail: String {
        let limit = level.mistakeLimit.map { L10n.t("levels.maxMistakes", $0) } ?? L10n.t("levels.noLimit")
        return "\(level.difficulty.title) · ★★★ \(level.parSeconds / 60):\(String(format: "%02d", level.parSeconds % 60)) · \(limit)"
    }

    private func status(_ p: LevelProgress, _ unlocked: Bool) -> String {
        if p.isCompleted { return L10n.t("levels.mastered") }
        return unlocked ? L10n.t("levels.ready") : L10n.t("levels.locked")
    }
}

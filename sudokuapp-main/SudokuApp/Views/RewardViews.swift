import SwiftUI

/// 1–3 filled/empty stars.
struct StarRow: View {
    let count: Int
    var total: Int = 3
    var size: CGFloat = 16

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<total, id: \.self) { i in
                Image(systemName: i < count ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(i < count ? Color.yellow : Color.secondary.opacity(0.5))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L10n.t("stars.a11y", count, total))
    }
}

/// The reward breakdown shown on the completion screen.
struct RewardCard: View {
    let reward: RewardSummary

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(L10n.t("reward.title")).font(.headline)
                if reward.isReplay {
                    Text(L10n.t("reward.replay"))
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(Color.secondary.opacity(0.2), in: Capsule())
                }
                Spacer()
            }

            ForEach(reward.lines) { line in
                HStack {
                    Text(line.label).foregroundStyle(.secondary)
                    Spacer()
                    if line.xp > 0 { Text("+\(line.xp) XP").monospacedDigit() }
                    if line.coins > 0 { Text("+\(line.coins) 🪙").monospacedDigit() }
                }
                .font(.subheadline)
            }

            Divider()
            HStack {
                Text(L10n.t("reward.total")).font(.subheadline.weight(.semibold))
                Spacer()
                Label("+\(reward.xp) XP", systemImage: "sparkles")
                Label("+\(reward.coins)", systemImage: "circle.hexagongrid.fill")
                    .foregroundStyle(.orange)
            }
            .font(.subheadline.weight(.semibold).monospacedDigit())

            if reward.leveledUp {
                banner("arrow.up.circle.fill", L10n.t("reward.levelUp", reward.newPlayerLevel), .green)
            }
            if let rank = reward.newRank {
                banner(rank.symbol, L10n.t("reward.newRank", rank.title), .purple)
            }
            ForEach(reward.unlockedSkins) { skin in
                banner("paintpalette.fill", L10n.t("reward.skinUnlocked", skin.name), .blue)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private func banner(_ symbol: String, _ text: String, _ tint: Color) -> some View {
        Label(text, systemImage: symbol)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
    }
}

/// Compact rank / level / XP / coins / stars summary used on Home and the Levels tab.
struct ProfileCard: View {
    @EnvironmentObject private var progression: ProgressionStore

    var body: some View {
        let p = progression.profile
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: p.rank.symbol)
                    .font(.title2).foregroundStyle(.tint)
                VStack(alignment: .leading, spacing: 0) {
                    Text(p.rank.title).font(.headline)
                    Text(L10n.t("profile.level", p.level)).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Label("\(progression.totalStars)", systemImage: "star.fill")
                    .foregroundStyle(.yellow)
                Label("\(p.coins)", systemImage: "circle.hexagongrid.fill")
                    .foregroundStyle(.orange)
            }
            .font(.subheadline.weight(.semibold).monospacedDigit())

            ProgressView(value: p.levelProgress)
            Text(L10n.t("profile.toNext", p.xpToNextLevel, p.level + 1))
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

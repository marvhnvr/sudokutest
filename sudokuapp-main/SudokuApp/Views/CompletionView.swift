import SwiftUI

/// Shown after a puzzle is solved: the score, the breakdown, and the next actions.
struct CompletionView: View {
    @EnvironmentObject private var viewModel: GameViewModel
    @EnvironmentObject private var progression: ProgressionStore

    var body: some View {
        let session = viewModel.lastSession
        VStack(spacing: 28) {
            Spacer()

            VStack(spacing: 12) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.tint)
                Text(L10n.t("done.solved"))
                    .font(.largeTitle.bold())
                if let level = viewModel.lastReward?.level {
                    Text(L10n.t("done.levelTitle", level.id, level.title))
                        .font(.headline)
                        .foregroundStyle(level.difficulty.tint)
                    StarRow(count: viewModel.lastReward?.stars ?? 0, size: 34)
                } else if let session {
                    Text(L10n.t("done.puzzle", session.difficulty.title))
                        .font(.headline)
                        .foregroundStyle(session.difficulty.tint)
                }
            }

            if let session {
                VStack(spacing: 0) {
                    ScoreBig(score: session.score)
                    Divider().padding(.vertical, 4)
                    StatRow(label: L10n.t("done.time"), value: session.formattedDuration, symbol: "clock")
                    StatRow(label: L10n.t("done.hints"), value: "\(session.hintsUsed)", symbol: "lightbulb")
                    StatRow(label: L10n.t("done.mistakes"), value: "\(session.mistakes)", symbol: "xmark.circle")
                }
                .padding(20)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                .padding(.horizontal, 24)
            }

            if let reward = viewModel.lastReward {
                RewardCard(reward: reward)
                    .padding(.horizontal, 24)
            }

            Spacer()

            VStack(spacing: 12) {
                if let next = viewModel.lastReward?.level?.next, progression.isUnlocked(next) {
                    Button {
                        viewModel.startLevel(next)
                    } label: {
                        Text(L10n.t("done.next", next.title))
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                }
                if let level = viewModel.lastReward?.level {
                    Button {
                        viewModel.startLevel(level)
                    } label: {
                        Text(L10n.t("done.replay"))
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.bordered)
                } else if let session {
                    Button {
                        viewModel.startNewGame(session.difficulty)
                    } label: {
                        Text(L10n.t("done.again", session.difficulty.title))
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                }
                Button {
                    viewModel.screen = .home
                } label: {
                    Text(L10n.t("done.home"))
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.bordered)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SkinBackground(skin: viewModel.currentSkin))
        .tint(viewModel.currentSkin.accent)
        .preferredColorScheme(viewModel.currentSkin.scheme)
    }
}

private struct ScoreBig: View {
    let score: Int
    var body: some View {
        VStack(spacing: 2) {
            Text("\(score)")
                .font(.system(size: 52, weight: .bold, design: .rounded))
                .foregroundStyle(.tint)
            Text(L10n.t("done.points"))
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .tracking(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

private struct StatRow: View {
    let label: String
    let value: String
    let symbol: String
    var body: some View {
        HStack {
            Label(label, systemImage: symbol)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.body.monospacedDigit().weight(.semibold))
        }
        .padding(.vertical, 8)
    }
}

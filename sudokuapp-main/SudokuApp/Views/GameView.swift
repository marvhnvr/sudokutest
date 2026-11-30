import SwiftUI

/// The playing screen: status bar, the board, the number pad, and the action row
/// (undo, erase, notes, hint).
struct GameView: View {
    @EnvironmentObject private var viewModel: GameViewModel
    @EnvironmentObject private var progression: ProgressionStore
    @State private var showQuitConfirm = false

    var body: some View {
        VStack(spacing: 16) {
            statusBar
            boardArea
            Spacer(minLength: 0)
            actionRow
            NumberPad { viewModel.enter($0) }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SkinBackground(skin: viewModel.currentSkin))
        .tint(viewModel.currentSkin.accent)
        .preferredColorScheme(viewModel.currentSkin.scheme)
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog(L10n.t("game.leave"), isPresented: $showQuitConfirm, titleVisibility: .visible) {
            Button(L10n.t("game.saveQuit")) { viewModel.quitToHome() }
            Button(L10n.t("home.continue"), role: .cancel) {}
        } message: {
            Text(L10n.t("game.leave.message"))
        }
    }

    // MARK: Status bar

    private var statusBar: some View {
        HStack {
            Button { showQuitConfirm = true } label: {
                Image(systemName: "chevron.left").font(.headline)
            }
            .accessibilityLabel(L10n.t("common.back"))

            Spacer()

            Label(titleText, systemImage: viewModel.difficulty.symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(viewModel.difficulty.tint)

            Spacer()

            HStack(spacing: 14) {
                if viewModel.mistakes > 0 || viewModel.mistakeCap != nil {
                    Label(mistakeText, systemImage: "xmark.circle")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.red)
                        .labelStyle(.titleAndIcon)
                }
                Button { viewModel.togglePause() } label: {
                    Label(viewModel.formattedElapsed,
                          systemImage: viewModel.isPaused ? "play.fill" : "pause.fill")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.primary)
                }
            }
        }
    }

    private var mistakeText: String {
        viewModel.mistakeCap.map { "\(viewModel.mistakes)/\($0)" } ?? "\(viewModel.mistakes)"
    }

    private var titleText: String {
        if let level = viewModel.activeLevel { return L10n.t("game.levelTitle", level.id, level.difficulty.title) }
        return viewModel.difficulty.title
    }

    // MARK: Board

    private var boardArea: some View {
        ZStack {
            BoardView()
                .padding(4)
                .background(viewModel.currentSkin.surface, in: RoundedRectangle(cornerRadius: 8))
                .blur(radius: (viewModel.isPaused || viewModel.isGameOver) ? 14 : 0)

            if viewModel.isPaused {
                VStack(spacing: 12) {
                    Image(systemName: "pause.circle.fill").font(.system(size: 50))
                    Text(L10n.t("game.paused")).font(.title2.bold())
                    Button(L10n.t("game.resume")) { viewModel.togglePause() }
                        .buttonStyle(.borderedProminent)
                }
                .foregroundStyle(.primary)
            }

            if viewModel.isGameOver {
                VStack(spacing: 12) {
                    Image(systemName: "xmark.octagon.fill").font(.system(size: 50)).foregroundStyle(.red)
                    Text(viewModel.activeLevel == nil ? L10n.t("game.over") : L10n.t("game.levelFailed"))
                        .font(.title2.bold())
                    Text(L10n.t("game.tooManyMistakes")).font(.subheadline).foregroundStyle(.secondary)
                    Button(L10n.t("game.retry")) { viewModel.retry() }
                        .buttonStyle(.borderedProminent)
                    Button(L10n.t("common.back")) { viewModel.quitToHome() }
                        .buttonStyle(.bordered)
                }
                .foregroundStyle(.primary)
            }
        }
    }

    // MARK: Actions

    private var actionRow: some View {
        HStack(spacing: 0) {
            ActionButton(title: L10n.t("game.undo"), symbol: "arrow.uturn.backward") { viewModel.undo() }
            ActionButton(title: L10n.t("game.erase"), symbol: "eraser") { viewModel.erase() }
            ActionButton(title: L10n.t("game.notes"),
                         symbol: viewModel.isNotesMode ? "pencil.circle.fill" : "pencil.circle",
                         highlighted: viewModel.isNotesMode) { viewModel.toggleNotesMode() }
            ActionButton(title: L10n.t("game.hint"), symbol: "lightbulb",
                         badge: viewModel.hintsUsed > 0 ? "\(viewModel.hintsUsed)" : nil) {
                viewModel.useHint()
            }
        }
    }
}

/// One labelled icon button in the action row.
private struct ActionButton: View {
    let title: String
    let symbol: String
    var highlighted: Bool = false
    var badge: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: symbol)
                        .font(.system(size: 24))
                        .frame(width: 30, height: 30)
                    if let badge {
                        Text(badge)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(4)
                            .background(Circle().fill(.red))
                            .offset(x: 10, y: -8)
                    }
                }
                Text(title).font(.caption)
            }
            .foregroundStyle(highlighted ? Color.accentColor : Color.primary)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

/// The 1–9 number pad. Each key shows how many of that digit remain to be placed
/// and disables itself once all nine are on the board.
private struct NumberPad: View {
    @EnvironmentObject private var viewModel: GameViewModel
    @EnvironmentObject private var progression: ProgressionStore
    let onTap: (Int) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...9, id: \.self) { digit in
                let remaining = viewModel.remaining(for: digit)
                Button { onTap(digit) } label: {
                    VStack(spacing: 2) {
                        Text("\(digit)")
                            .font(.system(size: 28, weight: .semibold, design: .rounded))
                        Text(remaining > 0 ? "\(remaining)" : " ")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .padding(.vertical, 6)
                    .background(viewModel.currentSkin.surface.opacity(0.9), in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .disabled(remaining == 0)
                .opacity(remaining == 0 ? 0.35 : 1)
            }
        }
    }
}

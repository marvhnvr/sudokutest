import SwiftUI

/// Skin picker: preview, name, unlock requirement, and an equip / unlock button.
struct SkinsView: View {
    @EnvironmentObject private var progression: ProgressionStore

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                ProfileCard()
                Text(L10n.t("skins.note"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(BackgroundSkin.all) { skin in
                        SkinCard(skin: skin)
                    }
                }
            }
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(L10n.t("skins.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct SkinCard: View {
    @EnvironmentObject private var progression: ProgressionStore
    let skin: BackgroundSkin

    var body: some View {
        let state = progression.state(of: skin)
        VStack(spacing: 8) {
            SkinPreview(skin: skin)
                .aspectRatio(1, contentMode: .fit)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.accentColor, lineWidth: state == .equipped ? 3 : 0)
                )
            Text(skin.name).font(.subheadline.weight(.semibold))
            Text(statusText(state))
                .font(.caption).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            button(state)
        }
        .padding(10)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func statusText(_ state: ProgressionStore.SkinState) -> String {
        switch state {
        case .equipped: return L10n.t("skins.equipped")
        case .unlocked: return L10n.t("skins.unlocked")
        case .lockedAutomatic(let text): return text
        case .purchasable(let cost, _): return L10n.t("skins.needs", cost)
        }
    }

    @ViewBuilder
    private func button(_ state: ProgressionStore.SkinState) -> some View {
        switch state {
        case .equipped:
            Label(L10n.t("skins.inUse"), systemImage: "checkmark.circle.fill")
                .font(.caption.weight(.semibold)).foregroundStyle(.tint)
        case .unlocked:
            Button(L10n.t("skins.equip")) { progression.equip(skin) }
                .buttonStyle(.borderedProminent).controlSize(.small)
        case .lockedAutomatic:
            Button(L10n.t("levels.locked")) {}.buttonStyle(.bordered).controlSize(.small).disabled(true)
        case .purchasable(let cost, let affordable):
            Button(L10n.t("skins.unlockFor", cost)) {
                if progression.purchase(skin) { progression.equip(skin) }
            }
            .buttonStyle(.borderedProminent).controlSize(.small).disabled(!affordable)
        }
    }
}

/// Miniature board drawn with the skin's own colours.
private struct SkinPreview: View {
    let skin: BackgroundSkin

    var body: some View {
        ZStack {
            SkinBackground(skin: skin).clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { r in
                    HStack(spacing: 0) {
                        ForEach(0..<3, id: \.self) { c in
                            Text((r * 3 + c) % 2 == 0 ? "\((r * 3 + c) % 9 + 1)" : "")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundStyle(skin.scheme == .dark ? Color.white : Color.black)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .overlay(Rectangle().stroke(skin.boxLine.opacity(0.5), lineWidth: 0.5))
                        }
                    }
                }
            }
            .background(skin.surface)
            .overlay(Rectangle().stroke(skin.boxLine, lineWidth: 1.5))
            .padding(18)
        }
        .environment(\.colorScheme, skin.scheme ?? .light)
    }
}

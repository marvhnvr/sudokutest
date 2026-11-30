import SwiftUI

/// Über-die-App-Tab: was die App ist, wer sie entwickelt und die Version.
struct AboutView: View {

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // App card
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            Image(systemName: "square.grid.3x3.fill")
                                .font(.system(size: 34))
                                .foregroundStyle(.tint)
                            Text("Sudoku")
                                .font(.title3.bold())
                        }
                        Text(L10n.t("about.description"))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                    // Developer card
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L10n.t("about.developer").uppercased())
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Label("Marvin Hische", systemImage: "person.fill")
                            .padding(.vertical, 14)
                            .padding(.horizontal, 18)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }

                    // Version card
                    HStack {
                        Text(L10n.t("about.version"))
                        Spacer()
                        Text(AppInfo.displayVersion).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 14)
                    .padding(.horizontal, 18)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(L10n.t("tab.about"))
        }
    }
}

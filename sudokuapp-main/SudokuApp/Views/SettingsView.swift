import SwiftUI

/// Gameplay preferences plus the app's about/legal info. All toggles persist through
/// the view model (UserDefaults-backed).
struct SettingsView: View {
    @EnvironmentObject private var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section(L10n.t("settings.assistance")) {
                    Toggle(L10n.t("settings.highlightConflicts"), isOn: $viewModel.highlightConflicts)
                    Toggle(L10n.t("settings.highlightSame"), isOn: $viewModel.highlightSameNumber)
                    Toggle(L10n.t("settings.autoRemoveNotes"), isOn: $viewModel.autoRemoveNotes)
                }

                Section {
                    Toggle(L10n.t("settings.limitMistakes"), isOn: $viewModel.limitMistakes)
                } header: {
                    Text(L10n.t("settings.challenge"))
                } footer: {
                    Text(L10n.t("settings.limitMistakes.footer"))
                }

                Section(L10n.t("tab.about")) {
                    LabeledContent(L10n.t("about.version"), value: AppInfo.displayVersion)
                    LabeledContent(L10n.t("settings.ageRating"), value: "14+")
                    Text(L10n.t("settings.aboutText"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(L10n.t("settings.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(L10n.t("common.done")) { dismiss() }
                }
            }
        }
    }
}

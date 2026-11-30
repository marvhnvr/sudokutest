import Foundation

/// Zentrale Lokalisierung. Sichtbare Texte werden über stabile Schlüssel aus
/// `Resources/<sprache>.lproj/Localizable.strings` geladen; Persistenz-Keys und IDs
/// bleiben davon unberührt. Eine weitere Sprache = ein weiterer `.lproj`-Ordner.
enum L10n {
    static func t(_ key: String) -> String {
        NSLocalizedString(key, value: key, comment: "")
    }

    static func t(_ key: String, _ args: CVarArg...) -> String {
        String(format: NSLocalizedString(key, value: key, comment: ""),
               locale: Locale.current, arguments: args)
    }
}

/// Anzeige-Version der App (About- und Einstellungsbereich).
enum AppInfo {
    static let displayVersion = "0.8"
}

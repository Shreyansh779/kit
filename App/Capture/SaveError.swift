import Foundation

/// What Shortcuts shows when something couldn't be saved.
struct SaveError: Error, CustomLocalizedStringResourceConvertible {
    let message: String
    var localizedStringResource: LocalizedStringResource { "\(message)" }
}

/// Apple's public copy of a signed shortcut, as iCloud describes it.
struct SharedShortcut: Decodable {
    struct Fields: Decodable { let shortcut: Field }
    struct Field: Decodable { let value: File }
    struct File: Decodable { let downloadURL: String }

    let fields: Fields

    /// Where its contents are. iCloud leaves a gap for a file name.
    var address: String { fields.shortcut.value.downloadURL.replacing("${f}", with: "copy") }
}

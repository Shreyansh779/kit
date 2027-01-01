import AppIntents

/// Lets Shortcuts show the choices.
extension Purpose: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Purpose"
    static let caseDisplayRepresentations: [Purpose: DisplayRepresentation] = [
        .food: "Food", .travel: "Travel", .shopping: "Shopping", .fun: "Fun", .bills: "Bills", .other: "Other",
    ]
}

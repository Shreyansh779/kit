import Foundation

/// A goal while it is being typed.
struct GoalDraft {
    var name = ""
    var price = ""
    /// Chosen by hand. Nil to go by the name.
    var kit: Kit.ID?

    /// What it gets built as. Nil when nothing fits the name.
    @MainActor var drawing: Kit.ID? { kit ?? KitShelf.shared.picker.pick(name) }

    /// Nil until there is a name and a price.
    @MainActor var goal: Goal? {
        let name = name.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, let price = paise(price) else { return nil }
        // Whole rupees, so the last part is never a few paise.
        return Goal(name: name, kit: drawing ?? "piggy bank", price: (price + 99) / 100 * 100)
    }
}

import SwiftUI

/// Every kit there is, for when the guess is wrong.
struct KitChooser: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var kit: Kit.ID?
    @State private var search = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10, alignment: .top), count: 3), spacing: 16) {
                    ForEach(found) { kit in
                        Button { choose(kit) } label: { KitCard(kit: kit, isChosen: kit.id == self.kit) }.buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .overlay {
                if found.isEmpty { ContentUnavailableView.search(text: search) }
            }
            .background(.white)
            .navigationTitle("Pick a kit")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
        .foregroundStyle(.ink)
        .tint(.ink)
    }

    /// The best guess for the words typed comes first.
    private var found: [Kit] {
        let kits = KitShelf.shared.kits
        guard !search.isEmpty else { return kits }
        let guess = KitShelf.shared.picker.pick(search)
        return kits.filter { $0.id == guess } + kits.filter { $0.id != guess && $0.name.localizedStandardContains(search) }
    }

    private func choose(_ kit: Kit) {
        self.kit = kit.id
        dismiss()
    }
}

import SwiftUI

/// A payment, money that came in or money saved: to add, change or delete.
struct EntrySheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    let isNew: Bool
    @State private var entry: Entry
    @State private var amount: String
    @State private var name: String
    @State private var isTyping: Bool
    /// Worked out from the name, so a better name can still change it.
    @State private var guess: Purpose?
    @State private var isRepeat = false
    @State private var isDeleting = false

    init(entry: Entry, isNew: Bool) {
        self.isNew = isNew
        _entry = State(initialValue: entry)
        _amount = State(initialValue: entry.amount > 0 ? typed(entry.amount) : "")
        _name = State(initialValue: entry.name ?? "")
        _isTyping = State(initialValue: entry.amount == 0)
    }

    var body: some View {
        PanelSheet {
            EntryHeading(entry: edited ?? entry, isNew: isNew, isTyping: isTyping)
            if isTyping {
                AmountField(label: "Amount", text: $amount, isFirst: isNew).padding(.top, 16)
                if entry.kind != .saved {
                    WordField(label: "Name", example: entry.kind == .paid ? "Who did you pay?" : "Who sent it?", text: $name).padding(.top, 10)
                }
                if isNew {
                    DatePicker("When", selection: $entry.date, in: ...Date.now).font(.text(17, .bold)).padding(.top, 10)
                }
            } else {
                Button(entry.kind == .saved ? "Change the amount" : "Change the amount or name") { isTyping = true }.buttonStyle(.link)
            }
            if isRepeat {
                Text("You already saved this one, so it won’t count twice.").font(.text(16, .semibold)).padding(.top, 12)
            } else if isNew, let edited, edited.usesBudget {
                LeftBox(payment: edited).padding(.top, 16)
            }
            switch entry.kind {
            case .paid: PaymentChips(payment: edited ?? entry, entry: $entry).padding(.top, 18)
            case .received: SenderChips(chosen: entry.name) { name = $0 }.padding(.top, 18)
            case .saved: EmptyView()
            }
            Button(isNew ? "Save payment" : "Save changes", action: save).buttonStyle(.big).disabled(edited == nil).padding(.top, 20)
            if isNew {
                Button("Don’t save") { dismiss() }.buttonStyle(.quiet)
            } else {
                Button("Delete this") { isDeleting = true }
                    .buttonStyle(.quiet)
                    .confirmationDialog("Delete this?", isPresented: $isDeleting) {
                        Button("Delete it", role: .destructive, action: delete)
                    } message: {
                        Text("Kit will act as if it never happened.")
                    }
            }
        }
        .onChange(of: name) { guessPurpose() }
    }

    /// What would be saved. Nil until there is an amount.
    private var edited: Entry? {
        guard let amount = paise(amount) else { return nil }
        let name = name.trimmingCharacters(in: .whitespaces)
        var edited = entry
        edited.amount = amount
        edited.name = name.isEmpty ? nil : name
        return edited
    }

    private func guessPurpose() {
        entry.name = name
        guard entry.kind == .paid, entry.purpose == guess else { return }
        guess = store.ledger.purpose(for: name)
        entry.purpose = guess
    }

    private func save() {
        guard let edited else { return }
        if isNew {
            isRepeat = store.change { $0.add(edited) } == nil
        } else {
            store.change { $0.update(edited) }
        }
        if !isRepeat, !store.isInTrouble { dismiss() }
    }

    private func delete() {
        store.change { $0.remove(entry.id) }
        if !store.isInTrouble { dismiss() }
    }
}

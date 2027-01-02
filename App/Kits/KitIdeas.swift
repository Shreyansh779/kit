import SwiftUI

/// Things to save for, to tap instead of typing.
struct KitIdeas: View {
    @Binding var name: String
    let fill: Color

    private static let ideas = ["Valorant skin", "PS5", "Controller", "Gaming chair", "Sneakers", "Goa trip", "Headphones", "Hoodie", "Concert ticket", "Keyboard", "Anime figure", "Bike"]

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(Self.ideas, id: \.self) { idea in
                    Button { name = idea } label: {
                        HStack(spacing: 8) {
                            KitPicture(art: KitShelf.shared.art(KitShelf.shared.picker.pick(idea) ?? "piggy bank"))
                                .padding(5)
                                .frame(width: 40, height: 40)
                                .background(.ground, in: .rect(cornerRadius: 10))
                                .accessibilityHidden(true)
                            Text(idea).font(.text(16, .bold))
                        }
                        .padding(4)
                        .padding(.trailing, 10)
                        .background(fill, in: .rect(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }
}

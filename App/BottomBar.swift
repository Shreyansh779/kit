import SwiftUI

struct BottomBar: View {
    @Binding var page: Page
    @Namespace private var pill

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Page.allCases) { item in
                Button { page = item } label: {
                    VStack(spacing: 2) {
                        item.icon.frame(width: 24, height: 24)
                        Text(item.title).font(.text(13, .bold))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .foregroundStyle(page == item ? .ink : .white)
                .background {
                    if page == item {
                        RoundedRectangle(cornerRadius: 19).fill(.white).matchedGeometryEffect(id: "pill", in: pill)
                    }
                }
                .accessibilityAddTraits(page == item ? .isSelected : [])
                .accessibilityShowsLargeContentViewer()
            }
        }
        .padding(5)
        .frame(height: 64)
        .background(.ink, in: .rect(cornerRadius: 24))
        .shadow(color: .ink.opacity(0.3), radius: 12, y: 8)
        .animation(.smooth(duration: 0.34), value: page)
        .sensoryFeedback(.selection, trigger: page)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}

private extension Page {
    @MainActor var icon: LineIcon {
        switch self {
        case .home: .home
        case .spending: .spending
        case .kits: .kits
        }
    }
}
